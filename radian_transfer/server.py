import os
from typing import Optional
from uuid import UUID

import flask
import flask_limiter
from flask_login import LoginManager
import flask_login
from flask_wtf import FlaskForm
from wtforms import PasswordField, StringField
from wtforms.validators import EqualTo, InputRequired, Length

from radian_transfer.errors import UserError
from radian_transfer.forms import NotPwned, strip_safe
from radian_transfer.users import User

app = flask.Flask(__name__)
app.secret_key = os.environ["FLASK_SECRET_KEY"]

login_manager = LoginManager()
login_manager.init_app(app)


@login_manager.user_loader
def load_user(user_id: str) -> Optional[User]:
    try:
        u = User()
        if not u.load_by_flask_login_uid(UUID(user_id)):
            return None
        return u
    except Exception:
        return None


@app.route("/")
@app.route("/signout", methods=["POST"])
def route_index():
    signout_form = FlaskForm()
    if signout_form.validate_on_submit():
        flask_login.logout_user()
        return flask.redirect("/")
    if flask_login.current_user.is_authenticated:
        return flask.render_template("dashboard.html", signout_form=signout_form)
    return flask.render_template("landing.html")


@app.route("/login")
def route_login():
    return flask.render_template("login.html")


@app.route("/login/password", methods=["GET", "POST"])
def route_login_password():
    form = LoginPasswordForm()
    if form.validate_on_submit():
        u = User()
        if not u.load_by_username(form.username.value):
            pass


class SignupUsernamePasswordForm(FlaskForm):

    username = StringField(
        "Username",
        filters=[strip_safe],
        validators=[
            InputRequired("Username can't be empty"),
            Length(
                min=1,
                max=64,
                message="Username must be between %(min)d and %(max)d characters",
            ),
        ],
    )

    password = PasswordField(
        "Password",
        filters=[strip_safe],
        validators=[
            InputRequired("Password can't be empty"),
            Length(
                min=1,
                max=64,
                message="Password must be between %(min)d and %(max)d characters",
            ),
            EqualTo("confirm_password", "Passwords don't match"),
            NotPwned(),
        ],
    )

    confirm_password = PasswordField(
        "Confirm password",
        filters=[strip_safe],
        validators=[
            InputRequired(),
        ],
    )


class LoginPasswordForm(FlaskForm):

    username = StringField(
        "Username",
        filters=[strip_safe],
        validators=[
            InputRequired(),
        ],
    )

    password = PasswordField(
        "Password",
        filters=[strip_safe],
        validators=[
            InputRequired(),
        ],
    )


@app.route("/signup/username-password", methods=["GET", "POST"])
def route_signup_username_password():
    form = SignupUsernamePasswordForm()
    if form.validate_on_submit():
        u = User()
        u.create_with_username_and_password(form.username.data, form.password.data)
        assert flask_login.login_user(u, remember=True)
        flask.flash("Created your account and logged in")
        return flask.redirect("/")
    return flask.render_template("signup/username-password.html", form=form)


@app.route("/login/password", methods=["GET", "POST"])
def route_login_password():
    form = LoginPasswordForm()
    if form.validate_on_submit():
        u = User()
        u.create_with_username_and_password(form.username.data, form.password.data)
        assert flask_login.login_user(u, remember=True)
        flask.flash("Created your account and logged in")
        return flask.redirect("/")
    return flask.render_template("signup/username-password.html", form=form)
