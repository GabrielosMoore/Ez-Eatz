# -*- coding: utf-8 -*-

from odoo import models, fields, api

class SaleOrderLine(models.Model):
    _inherit = ['sale.order.line']

    order_processed = fields.Boolean(
        string=u'Order Processed',
        default=False        
    )
    order_processed_time = fields.Datetime('Processed Time', compute='_get_processed_time', store=True)
    
    @api.multi
    @api.depends('order_processed')
    def _get_processed_time(self):
        for rec in self:
            if rec.order_processed:
                rec.order_processed_time = fields.Datetime.now()



