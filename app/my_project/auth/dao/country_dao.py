from app.my_project import db
from app.my_project.auth.domain.country import Country

class CountryDAO:
    def get_all(self):
        return Country.query.all()

    def get_by_id(self, country_id):
        return Country.query.get(country_id)

    def create(self, country):
        db.session.add(country)
        db.session.commit()
        return country

    def update(self, country_id, new_data):
        country = Country.query.get(country_id)
        if country:
            country.code = new_data.get('code', country.code)
            country.name = new_data.get('name', country.name)
            db.session.commit()
        return country

    def delete(self, country_id):
        country = Country.query.get(country_id)
        if country:
            db.session.delete(country)
            db.session.commit()
            return True
        return False