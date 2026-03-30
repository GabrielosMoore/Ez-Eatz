# -*- coding: utf-8 -*-

from odoo import models, fields, api

class PushNotificationSettings(models.TransientModel):
    _inherit = 'res.config.settings'

    default_key = fields.Char(string="Your Key Here", default_model='push-notifications.notification')
