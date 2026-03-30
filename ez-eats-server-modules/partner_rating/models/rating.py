# -*- coding: utf-8 -*-

from odoo import models, fields, api

# A notification has a title and a body


class Rating(models.Model):
    _name = 'rating'
    _description = "Rating List"

    sale_order_id = fields.Many2one(string=u'Sale Order',
                                    comodel_name='sale.order',
                                    ondelete='set null',
                                    )
    is_driver = fields.Boolean(string=u'Is Driver')
    partner_id = fields.Many2one(string=u'Partner',
                                 comodel_name='res.partner',
                                 ondelete='set null',
                                 index=True
                                 )
    rating = fields.Float(string=u'Rating',
                          default=0
                          )
    state = fields.Selection(string=u'State',
                             selection=[('draft', 'Draft'), ('done', 'Done')],
                             default='draft'
                             )
