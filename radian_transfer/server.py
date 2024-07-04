from typing import Optional
from uuid import UUID

import flask
import flask_limiter
from flask_login import LoginManager
import flask_login

from radian_transfer.errors import UserError
from radian_transfer.users import User

app = flask.Flask(__name__)
login_manager = LoginManager()
login_manager.init_app(app)


@login_manager.user_loader
def load_user(user_id: str) -> Optional[User]:
    try:
        return User(UUID(user_id))
    except Exception:
        return None


@app.route("/")
def index():
    if flask_login.current_user.is_authenticated:
        return f"You are logged in, user: {flask_login.current_user.uid}"
    return "You are not logged in"


@app.route("/<path:path>")
def route_get(path: str):
    return flask.render_template(path + ".html")


@app.route("/signup/username-password", methods=["POST"])
def route_signup_username_password_post():
    u = User()
    u.set_username_and_password(
        flask.request.form["username"],
        flask.request.form["password"],
        flask.request.form["confirm-password"],
    )
    u.db_insert()
    assert flask_login.login_user(u, remember=True)
    flask.flash("Created your account and logged in")
    return flask.redirect("/")
