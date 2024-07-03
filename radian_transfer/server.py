import flask
import flask_limiter
import flask_login
import psycopg2

app = flask.Flask(__name__)


@app.route("/signup")
def route_signup():
    return flask.render_template("signup.html")
