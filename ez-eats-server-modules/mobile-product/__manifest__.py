# -*- coding: utf-8 -*-
{
    'name': "mobile-product",

    'summary': """
        This module exposes controller endpoints that add functionalities that are only available from web as templates""",

    'description': """
        Long description of module's purpose
    """,

    'author': "Sundae Bytes",
    'website': "https://www.sudaebytes.com",

    # Categories can be used to filter modules in modules listing
    # Check https://github.com/odoo/odoo/blob/12.0/odoo/addons/base/data/ir_module_category_data.xml
    # for the full list
    'category': 'Uncategorized',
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