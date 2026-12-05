from app.my_project import db
from app.my_project.auth.domain.city import City

class CityDAO:
    def get_all(self):
        return City.query.all()

    def get_by_id(self, city_id):
        return City.query.get(city_id)

    def create(self, city):
        db.session.add(city)
        db.session.commit()
        return city

    def update(self, city_id, new_data):
        city = City.query.get(city_id)
        if city:
            city.name = new_data.get('name', city.name)
            city.country_id = new_data.get('country_id', city.country_id)
            db.session.commit()
        return city

    def delete(self, city_id):
        city = City.query.get(city_id)
        if city:
            db.session.delete(city)
            db.session.commit()
            return True
        return False