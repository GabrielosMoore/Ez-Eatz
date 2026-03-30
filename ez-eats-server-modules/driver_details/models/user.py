# -*- coding: utf-8 -*-

from odoo import models, fields, api


class User(models.Model):
    _inherit = ['res.users']

    # Control the state of the driver
    driver_state = fields.Char(
        string=u'Driver State',
        default="unavailable"
    )
    
