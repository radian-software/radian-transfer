import flask
import flask_limiter
import flask_login
import psycopg2

app = flask.Flask(__name__)


@app.route("/<path:path>")
def route_signup(path: str):
    return flask.render_template(path + ".html")
