# -*- coding: utf-8 -*-

from pyfcm import FCMNotification
from odoo import models, fields, api

# A user of the has an identifier attached to them. This identifier is used to know which phone to send push notification to.
# If a user had no token, then a notification can't get to them (e.g when logged out)
class ResUsers(models.Model):
    _inherit = 'res.users'

    fcm_registration_token = fields.Char(string="Registration Token")

    def pushRatingsNotification(self,title,body,sale_order_id,is_driver=True):
        # Send to single device.

        push_service = FCMNotification(api_key="AAAAzoV5wNw:APA91bFxOd4p9KGwthfK5kBfXxa88ZQooGzRBVOPE4PDCwoAa2CrhTnK5zRVFlVDkUI2jsqFqeln-ljvaCT8-3cf_zn7rqy05fK4HC0twoo_IiCB-BT_DGWwdcSvRv_qa0Ox2Rl_wunC")

        registration_id = self.fcm_registration_token
        message_title = title
        message_body = body

        so = self.env['sale.order'].browse(sale_order_id)
        # usr = self.env['res.users'].search([('partner_id','=',so.partner_id.id)])
        if is_driver:
            data_message = {
                                "click_action": "FLUTTER_NOTIFICATION_CLICK",
                                "messageType": "rating",
                                "status": "done",
                                "route": "driverRating",
                                "partnerId" : so.partner_id.id,
                                "saleOrderId" : so.id,
                            }
        else:
            # partner_ids = [rec.product_id.variant_seller_ids.name.id for rec in so.order_line]
            partner_ids = []
            for rec in so.order_line:
                for vendor_info in rec.product_id.variant_seller_ids:
                    partner_ids.append(vendor_info.name.id)
                    break
            partner_ids = list(set(partner_ids))
            data_message = {
                                "click_action": "FLUTTER_NOTIFICATION_CLICK",
                                "messageType": "rating",
                                "status": "done",
                                "route": "supplierRating",
                                "partnerIds" : partner_ids,
                                "saleOrderId" : sale_order_id,
                            }

        result = push_service.notify_single_device(registration_id=registration_id, 
        message_title=message_title, 
        message_body=message_body,
        data_message=data_message)

    def pushNotification(self,title,body,route):
        # Send to single device.

        push_service = FCMNotification(api_key="AAAAzoV5wNw:APA91bFxOd4p9KGwthfK5kBfXxa88ZQooGzRBVOPE4PDCwoAa2CrhTnK5zRVFlVDkUI2jsqFqeln-ljvaCT8-3cf_zn7rqy05fK4HC0twoo_IiCB-BT_DGWwdcSvRv_qa0Ox2Rl_wunC")

        registration_id = self.fcm_registration_token
        message_title = title
        message_body = body

        data_message = {
                            "click_action": "FLUTTER_NOTIFICATION_CLICK",
                            "messageType": "general",
                            "route": route,
                        }

        result = push_service.notify_single_device(registration_id=registration_id, 
        message_title=message_title, 
        message_body=message_body,
        data_message=data_message)
