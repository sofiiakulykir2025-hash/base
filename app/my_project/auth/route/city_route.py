from flask import Blueprint
from app.my_project.auth.controller.city_controller import CityController

city_bp = Blueprint('city', __name__, url_prefix='/api/cities')
controller = CityController()

@city_bp.route('', methods=['GET'])
def get_all_cities():
    return controller.find_all()

@city_bp.route('/<int:city_id>', methods=['GET'])
def get_city_by_id(city_id):
    return controller.find_by_id(city_id)

@city_bp.route('', methods=['POST'])
def create_city():
    return controller.create()

@city_bp.route('/<int:city_id>', methods=['PUT'])
def update_city(city_id):
    return controller.update(city_id)

@city_bp.route('/<int:city_id>', methods=['DELETE'])
def delete_city(city_id):
    return controller.delete(city_id)