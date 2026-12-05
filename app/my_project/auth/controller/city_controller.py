from flask import jsonify, request
from app.my_project.auth.service.city_service import CityService
from app.my_project.auth.domain.city import CityDTO

class CityController:
    def __init__(self):
        self.service = CityService()
        self.schema = CityDTO()
        self.schemas = CityDTO(many=True)

    def find_all(self):
        cities = self.service.get_all()
        return jsonify(self.schemas.dump(cities)), 200

    def find_by_id(self, city_id):
        city = self.service.get_by_id(city_id)
        if not city:
            return jsonify({"message": "City not found"}), 404
        return jsonify(self.schema.dump(city)), 200

    def create(self):
        data = request.get_json()
        city = self.service.create(data)
        return jsonify(self.schema.dump(city)), 201

    def update(self, city_id):
        data = request.get_json()
        city = self.service.update(city_id, data)
        if not city:
            return jsonify({"message": "City not found"}), 404
        return jsonify(self.schema.dump(city)), 200

    def delete(self, city_id):
        success = self.service.delete(city_id)
        if not success:
            return jsonify({"message": "City not found"}), 404
        return jsonify({"message": "City deleted successfully"}), 200