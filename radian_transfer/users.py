import hashlib
from typing import Optional
from uuid import UUID, uuid4

import bcrypt
from flask_login import UserMixin
from psycopg.sql import SQL
import requests

from radian_transfer.db import pool as db
from radian_transfer.errors import UserError
from radian_transfer.log import log_error
from radian_transfer.phone import normalize_phone_number


class User(UserMixin):
    uid: UUID
    flask_login_uid: UUID
    username: Optional[str] = None
    password_bcrypt: Optional[str] = None
    email_address: Optional[str] = None
    phone_number: Optional[str] = None

    def _load(self, where, **values) -> bool:
        with db.connection(5) as conn:
            with conn.cursor() as curs:
                curs.execute(
                    SQL(
                        """
                SELECT customer_uid, login_name, email_address, phone_number, password_salted_hash, customer_uid_for_auth
                FROM customers
                WHERE {where}
                LIMIT 1
                """
                    ).format(where=SQL(where)),
                    values,
                )
                if not (record := curs.fetchone()):
                    return False
                (
                    self.uid,
                    self.username,
                    self.email_address,
                    self.phone_number,
                    self.password_bcrypt,
                    self.flask_login_uid,
                ) = record
                return True

    def load_by_flask_login_uid(self, uid: UUID) -> bool:
        return self._load("customer_uid_for_auth = %(uid)s", uid=uid)

    def load_by_username(self, username: str) -> bool:
        return self._load(
            "login_name = %(username)s OR email_address = %(email)s OR phone_number = %(phone)s",
            username=username,
            email=username,
            phone=normalize_phone_number(username),
        )

    def create_with_username_and_password(self, username: str, password: str):
        self.uid = uuid4()
        self.flask_login_uid = uuid4()
        self.username = username
        self.password_bcrypt = bcrypt.hashpw(
            password.encode(), bcrypt.gensalt()
        ).decode()
        with db.connection(5) as conn:
            with conn.cursor() as curs:
                curs.execute(
                    """
                    INSERT INTO customers (customer_uid, login_name, password_salted_hash, customer_uid_for_auth)
                    VALUES (%s, %s, %s, %s)
                    """,
                    (
                        self.uid,
                        self.username,
                        self.password_bcrypt,
                        self.flask_login_uid,
                    ),
                )

    # For flask-login
    def get_id(self):
        return str(self.flask_login_uid)
