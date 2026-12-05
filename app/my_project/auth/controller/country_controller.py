from flask import jsonify, request
from app.my_project.auth.service.country_service import CountryService
from app.my_project.auth.domain.country import CountryDTO

class CountryController:
    def __init__(self):
        self.service = CountryService()
        self.schema = CountryDTO()
        self.schemas = CountryDTO(many=True)

    def find_all(self):
        countries = self.service.get_all()
        return jsonify(self.schemas.dump(countries)), 200

    def find_by_id(self, country_id):
        country = self.service.get_by_id(country_id)
        if not country:
            return jsonify({"message": "Country not found"}), 404
        return jsonify(self.schema.dump(country)), 200

    def create(self):
        data = request.get_json()
        country = self.service.create(data)
        return jsonify(self.schema.dump(country)), 201

    def update(self, country_id):
        data = request.get_json()
        country = self.service.update(country_id, data)
        if not country:
            return jsonify({"message": "Country not found"}), 404
        return jsonify(self.schema.dump(country)), 200

    def delete(self, country_id):
        success = self.service.delete(country_id)
        if not success:
            return jsonify({"message": "Country not found"}), 404
        return jsonify({"message": "Country deleted successfully"}), 200