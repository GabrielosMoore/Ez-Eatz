# -*- coding: utf-8 -*-

from odoo import models, fields, api

class DriverLocationHistory(models.Model):
    _name = "driver.location.history"
    
    partner_id = fields.Many2one('res.partner', string='Driver', index=True)
    latitude = fields.Float("Latitude", digits=(16, 5))
    longitude = fields.Float("Longitude", digits=(16, 5))
    timestamp = fields.Datetime('Timestamp', readonly=True, default=lambda self: fields.datetime.now())