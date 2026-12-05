from flask import Blueprint
from app.my_project.auth.controller.country_controller import CountryController

country_bp = Blueprint('country', __name__, url_prefix='/api/countries')
controller = CountryController()

@country_bp.route('', methods=['GET'])
def get_all_countries():
    return controller.find_all()

@country_bp.route('/<int:country_id>', methods=['GET'])
def get_country_by_id(country_id):
    return controller.find_by_id(country_id)

@country_bp.route('', methods=['POST'])
def create_country():
    return controller.create()

@country_bp.route('/<int:country_id>', methods=['PUT'])
def update_country(country_id):
    return controller.update(country_id)

@country_bp.route('/<int:country_id>', methods=['DELETE'])
def delete_country(country_id):
    return controller.delete(country_id)