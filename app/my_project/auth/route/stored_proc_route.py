from flask import Blueprint
from my_project.auth.controller.stored_proc_controller import StoredProcController

stored_proc_bp = Blueprint('stored_proc', __name__)

stored_proc_bp.route('/cities', methods=['POST'])(StoredProcController.insert_city)
stored_proc_bp.route('/alerts/link', methods=['POST'])(StoredProcController.link_alert)
stored_proc_bp.route('/icons/noname', methods=['POST'])(StoredProcController.insert_noname_icons)
stored_proc_bp.route('/stats/temp/<agg_type>', methods=['GET'])(StoredProcController.get_temp_stat)
stored_proc_bp.route('/cities/split', methods=['POST'])(StoredProcController.split_cities)