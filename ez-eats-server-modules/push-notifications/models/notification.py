# -*- coding: utf-8 -*-

from odoo import models, fields, api

#A notification has a title and a body
class Notification(models.Model):
    _name ='push-notifications.notification'
    name = fields.Char(string="Title", required=True)
    details = fields.Char(string="Description", required=True)
