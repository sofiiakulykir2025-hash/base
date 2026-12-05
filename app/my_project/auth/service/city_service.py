from app.my_project.auth.dao.city_dao import CityDAO
from app.my_project.auth.domain.city import City

class CityService:
    def __init__(self):
        self.dao = CityDAO()

    def get_all(self):
        return self.dao.get_all()

    def get_by_id(self, city_id):
        return self.dao.get_by_id(city_id)

    def create(self, data):
        city = City(name=data.get('name'), country_id=data.get('country_id'))
        return self.dao.create(city)

    def update(self, city_id, data):
        return self.dao.update(city_id, data)

    def delete(self, city_id):
        return self.dao.delete(city_id)