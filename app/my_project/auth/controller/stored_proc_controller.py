from flask import request, jsonify
from my_project.auth.service.stored_proc_service import StoredProcService

class StoredProcController:
    @staticmethod
    def insert_city():
        data = request.get_json()
        try:
            res = StoredProcService.insert_city(data['country_id'], data['name'])
            return jsonify({"status": "success", "data": res}), 201
        except Exception as e:
            return jsonify({"status": "error", "message": str(e)}), 400

    @staticmethod
    def link_alert():
        data = request.get_json()
        try:
            res = StoredProcService.link_city_disaster_alert(
                data['city_name'], data['disaster_name'], data['title'], data['start_time']
            )
            return jsonify({"status": "success", "data": res}), 201
        except Exception as e:
            return jsonify({"status": "error", "message": str(e)}), 400

    @staticmethod
    def insert_noname_icons():
        try:
            res = StoredProcService.insert_noname_icons()
            return jsonify({"status": "success", "data": res}), 201
        except Exception as e:
            return jsonify({"status": "error", "message": str(e)}), 400

    @staticmethod
    def get_temp_stat(agg_type: str):
        try:
            res = StoredProcService.get_hourly_temp_stat(agg_type)
            return jsonify({"status": "success", "data": res}), 200
        except Exception as e:
            return jsonify({"status": "error", "message": str(e)}), 400

    @staticmethod
    def split_cities():
        try:
            res = StoredProcService.split_cities_randomly()
            return jsonify({"status": "success", "data": res}), 200
        except Exception as e:
            return jsonify({"status": "error", "message": str(e)}), 400