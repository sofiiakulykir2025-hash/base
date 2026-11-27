from my_project.auth.dao.stored_proc_dao import StoredProcDAO

class StoredProcService:
    @staticmethod
    def insert_city(country_id: int, name: str):
        return StoredProcDAO.call_procedure('sp_insert_city', (country_id, name))

    @staticmethod
    def link_city_disaster_alert(city_name: str, disaster_name: str, title: str, start_time: str):
        return StoredProcDAO.call_procedure(
            'sp_link_city_disaster_alert',
            (city_name, disaster_name, title, start_time)
        )

    @staticmethod
    def insert_noname_icons():
        return StoredProcDAO.call_procedure('sp_insert_noname_icons')

    @staticmethod
    def get_hourly_temp_stat(agg_type: str):
        return StoredProcDAO.call_procedure('sp_get_hourly_temp_stat', (agg_type,))

    @staticmethod
    def split_cities_randomly():
        return StoredProcDAO.call_procedure('sp_split_cities_randomly_cursor')