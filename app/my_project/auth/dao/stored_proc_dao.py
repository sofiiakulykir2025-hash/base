import os
import yaml
import mysql.connector

def get_db_connection():
    config_path = os.path.join(os.path.dirname(__file__), '../../../../config/app.yml')
    with open(config_path, 'r', encoding='utf-8') as f:
        config = yaml.safe_load(f)['database']
    return mysql.connector.connect(**config)

class StoredProcDAO:
    @staticmethod
    def call_procedure(proc_name: str, args: tuple = ()):
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        try:
            cursor.callproc(proc_name, args)
            results = []
            for result in cursor.stored_results():
                results.extend(result.fetchall())
            conn.commit()
            return results
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()