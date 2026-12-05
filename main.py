import yaml
from flask import Flask
from app.my_project import db, ma

def create_app():
    app = Flask(__name__)
    
    
    with open('app/config/app.yml', 'r', encoding='utf-8') as f:
        config = yaml.safe_load(f)
        
    db_conf = config['db']
    app.config['SQLALCHEMY_DATABASE_URI'] = (
        f"mysql+pymysql://{db_conf['user']}:{db_conf['password']}@"
        f"{db_conf['host']}:{db_conf['port']}/{db_conf['database']}"
    )
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

    
    db.init_app(app)
    ma.init_app(app)

   
    from app.my_project.auth.route.country_route import country_bp
    from app.my_project.auth.route.city_route import city_bp

    app.register_blueprint(country_bp)
    app.register_blueprint(city_bp)

    
    with app.app_context():
        db.create_all()

    return app

app = create_app()

if __name__ == '__main__':
    print(">>> Запуск Flask-сервера...")
    app.run(debug=True, host='127.0.0.1', port=5000)