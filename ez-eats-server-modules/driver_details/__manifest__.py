# -*- coding: utf-8 -*-
{
    'name': "Driver Module",

    'summary': """
        Module that has the logic for the drivers application for the EZ Eats Project""",

    'description': """
        Module that has the logic for the drivers application for the EZ Eats Project
    """,

    'author': "Sundae Bytes Limited",
    'website': "https://www.sundaebytes.com",

    # for the full list
    'category': 'ezeats',
    'version': '0.1',

    # any module necessary for this one to work correctly
    'depends': ['base','sale'],

    # always loaded
    'data': [
        'security/ir.model.access.csv',
        'views/views.xml',
        'views/templates.xml',
        'views/hr_job_views.xml',
    ],

}