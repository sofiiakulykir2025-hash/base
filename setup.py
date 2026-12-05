from setuptools import setup, find_packages

setup(
    name='weather_backend',
    version='1.0.0',
    packages=find_packages(),
    include_package_package_data=True,
    install_requires=[
        'Flask',
        'Flask-SQLAlchemy',
        'Flask-Marshmallow',
        'marshmallow-sqlalchemy',
        'PyMySQL',
        'PyYAML',
    ],
)