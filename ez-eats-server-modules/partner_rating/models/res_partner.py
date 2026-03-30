# -*- coding: utf-8 -*-

from odoo import models, fields, api

#A notification has a title and a body
class Partner(models.Model):
    _inherit = ['res.partner']

    rating = fields.Float(
        compute='_compute_rating',
        string=u'Rating',
        default=0,
        store=True
    )
    
    rating_ids = fields.One2many(
        string=u'Ratings',
        comodel_name='rating',
        inverse_name='partner_id',
    )
    
    @api.depends('rating_ids')
    def _compute_rating(self):
        for rec in self:
            total = 0
            counter = 0
            for record in rec.rating_ids:
                total += record.rating 
                counter += 1
            rec.rating = total