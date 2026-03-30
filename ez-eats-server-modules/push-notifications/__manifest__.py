# -*- coding: utf-8 -*-
{
    'name': "push-notifications",

    'summary': """
        This module adds Google Firebase push notification capabilities to the system""",

    'description': """
        This module adds Google Firebase push notification capabilities to the system. 
    """,

    'author': "Sundae Bytes",
    'website': "https://www.sundaebytes.com",

    # Categories can be used to filter modules in modules listing
    # Check https://github.com/odoo/odoo/blob/12.0/odoo/addons/base/data/ir_module_category_data.xml
    # for the full list
    'category': 'notifications',
    'version': '0.1',

    # any module necessary for this one to work correctly
    'depends': ['base'],

    # always loaded
    'data': [
        # 'security/ir.model.access.csv',
        'views/views.xml',
        'views/templates.xml',
    ],
    # only loaded in demonstration mode
    'demo': [
        'demo/demo.xml',
    ],
}