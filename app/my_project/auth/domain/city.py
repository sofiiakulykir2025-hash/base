from app.my_project import db, ma

class City(db.Model):
    __tablename__ = 'cities'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    country_id = db.Column(db.Integer, db.ForeignKey('countries.id'), nullable=False)
    name = db.Column(db.String(100), nullable=False)


class CityDTO(ma.SQLAlchemyAutoSchema):
    class Meta:
        model = City
        load_instance = True
        include_fk = True