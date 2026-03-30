# -*- coding: utf-8 -*-
import odoo.http as http
from odoo.http import request
import logging
_logger = logging.getLogger(__name__)

class PushNotification(http.Controller):
    # A user must be authenticated in order to post to this URL. 
    @http.route('/pushnotification/user', type='json', auth='user', methods=['POST'])
    def updateUserToken(self, **args):
        token = args.get('token', False)
        request.env.user.write({'fcm_registration_token': token})
        _logger.info("Setting user %s token to %s " % (str(request.uid),token))
