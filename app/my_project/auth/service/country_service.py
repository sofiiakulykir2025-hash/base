from app.my_project.auth.dao.country_dao import CountryDAO
from app.my_project.auth.domain.country import Country

class CountryService:
    def __init__(self):
        self.dao = CountryDAO()

    def get_all(self):
        return self.dao.get_all()

    def get_by_id(self, country_id):
        return self.dao.get_by_id(country_id)

    def create(self, data):
        country = Country(code=data.get('code'), name=data.get('name'))
        return self.dao.create(country)

    def update(self, country_id, data):
        return self.dao.update(country_id, data)

    def delete(self, country_id):
        return self.dao.delete(country_id)