from flask import Flask
from my_project.auth.route.stored_proc_route import stored_proc_bp

def create_app():
    app = Flask(__name__)
    app.register_blueprint(stored_proc_bp, url_prefix='/api')
    return app