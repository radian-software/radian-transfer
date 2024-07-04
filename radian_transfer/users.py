import hashlib
from typing import Optional
from uuid import UUID, uuid4

import bcrypt
from flask_login import UserMixin
import requests

from radian_transfer.db import pool as db
from radian_transfer.errors import UserError
from radian_transfer.log import log_error


class User(UserMixin):
    uid: UUID
    flask_login_uid: UUID
    username: Optional[str] = None
    password_bcrypt: Optional[str] = None
    email_address: Optional[str] = None
    phone_number: Optional[str] = None

    def __init__(self, uid: Optional[UUID] = None):
        if uid:
            self._db_load(uid)
        else:
            self.uid = uuid4()
            self.flask_login_uid = uuid4()

    def _db_load(self, uid: UUID):
        self.uid = uid
        with db.connection(5) as conn:
            with conn.cursor() as curs:
                curs.execute(
                    """
                SELECT login_name, email_address, phone_number, password_salted_hash, customer_uid_for_auth
                FROM customers
                WHERE customer_uid = %s
                LIMIT 1
                """
                )
                assert (record := curs.fetchone())
                (
                    self.username,
                    self.email_address,
                    self.phone_number,
                    self.password_bcrypt,
                    self.flask_login_uid,
                ) = record

    # For flask-login
    def get_id(self):
        return str(self.flask_login_uid)

    def set_username_and_password(
        self, username: str, password: str, confirm_password: Optional[str] = None
    ):
        username = username.strip()
        password = password.strip()
        if confirm_password:
            confirm_password = confirm_password.strip()
        if not username:
            raise UserError("Username can't be empty")
        if len(username) > 64:
            raise UserError("Username can't be more than 64 characters")
        if not password:
            raise UserError("Password can't be empty")
        if len(password) > 64:
            raise UserError("Password can't be more than 64 characters")
        if confirm_password not in {password, None}:
            raise UserError("Passwords don't match")
        try:
            self._check_password_not_pwned(password)
        except UserError:
            raise
        except Exception as e:
            log_error("HIBP check", e)
        hashed = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()
        self.username = username
        self.password_bcrypt = hashed

    def _check_password_not_pwned(self, password: str):
        h = hashlib.sha1(password.encode()).hexdigest()
        resp = requests.get(f"https://api.pwnedpasswords.com/range/{h[:5]}", timeout=5)
        resp.raise_for_status()
        for line in resp.text.splitlines():
            if line[:35] == h[5:]:
                num_breaches = int(line[36:])
                raise UserError(
                    f"Password has appeared in {num_breaches} data breach(es) already"
                )

    def db_insert(self):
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
