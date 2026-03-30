# Part of Odoo. See LICENSE file for full copyright and licensing details.

from odoo import api, fields, models


class Job(models.Model):
    _inherit = "hr.job"

    is_driver = fields.Boolean(string=u'Is Driver',)
    
