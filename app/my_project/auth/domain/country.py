from app.my_project import db, ma
from app.my_project.auth.domain.city import City

class Country(db.Model):
    __tablename__ = 'countries'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    code = db.Column(db.String(5), nullable=False, unique=True)
    name = db.Column(db.String(100), nullable=False)

    cities = db.relationship('City', backref='country', lazy=True)


class CountryDTO(ma.SQLAlchemyAutoSchema):
    class Meta:
        model = Country
        load_instance = True
        include_relationships = True