# -*- coding: utf-8 -*-
# Part of Odoo. See LICENSE file for full copyright and licensing details.

from odoo import models, fields, api, _
from odoo.exceptions import UserError
from odoo.addons import decimal_precision as dp


class SaleOrder(models.Model):
    _inherit = 'sale.order'

    driver_rating_ids = fields.One2many(string=u'Driver rating',
                                       comodel_name='rating',
                                       inverse_name='sale_order_id',
                                       domain=[('is_driver', '=', True)],
                                       ondelete='set null',
                                       )

    restaurant_rating_ids = fields.One2many(string=u'Restaurant',
                                            comodel_name='rating',
                                            inverse_name='sale_order_id',
                                            domain=[('is_driver', '=', False)]
                                            )
