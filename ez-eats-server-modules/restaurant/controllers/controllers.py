# -*- coding: utf-8 -*-
import odoo.http as http
from odoo.http import request
import logging
_logger = logging.getLogger(__name__)
import json
import itertools
from datetime import datetime
import pytz

DATETIME_FORMAT = '%d %h %Y   %I:%M %p'

class Restaurant(http.Controller):
    # Validate if an actual logged in user can access the restaurant app
    @http.route('/restaurant/login', type='json', auth='user', methods=['POST'], csrf=False)
    def loginRestaurant(self, **args):
        # Get the parameters
        user = request.env.user
        return {"status":user.partner_id.supplier}

    @http.route('/restaurant/customOrder', type='json', auth='user', methods=['POST'], csrf=False)
    def customOrder(self, **args):

        fullName = args.get('fullName')
        price = args.get('price')
        phone = args.get('phone')
        addressOne = args.get('addressOne')
        city = args.get('city')
        order = args.get('order')

        user = request.env.user
        restaurant = user.partner_id

        custom_product = request.env['product.product'].sudo().search([('name','=',f"""Custom EZ Eats Order - {restaurant.name}""")])

        if not custom_product:
            custom_product = request.env['product.product'].sudo().create({
                'name': f"""Custom EZ Eats Order - {restaurant.name}""",
                'type': 'service',
                'variant_seller_ids': [(0, 0, {
                    'name' : restaurant.id
                })],
            })

        res_partner = request.env['res.partner'].sudo().create({
            'name': f"""{order} - {fullName}""",
            'street': addressOne,
            'street2': addressOne,
            'city': city,
            'partner_latitude': restaurant.partner_latitude,
            'partner_longitude': restaurant.partner_longitude,
        })
 
        sale_order = request.env['sale.order'].sudo().create({
            'partner_id' : res_partner.id,  
            'partner_invoice_id' : res_partner.id,
            'partner_shipping_id' : res_partner.id,
            'order_line': [
                (0, 0, {
                    'name': f"""Custom EZ Eats Order - {restaurant.name}""",
                    'product_id': custom_product.id,
                    'product_uom_qty': 1,
                    'price_unit': price
                })],
        })

        sale_order.action_confirm()
        return {"status":True}

    # Confirm order lines (requires sudo so i can't use write from mobile api)
    @http.route('/restaurant/confirmLines', type='json', auth='user', methods=['POST'], csrf=False)
    def confirmLines(self, **args):
        ids = args.get('ids')
        user = request.env.user
        restaurant = user.partner_id

        # A user should not proceed if he is not a restaurant
        if not restaurant.supplier:
            return {"status":False}
        
        sale_order_lines = request.env['sale.order.line'].sudo().search([('id','in',ids)])

        sale_order_ids = list(set([x.order_id.id for x in sale_order_lines]))
        rest_ids = []

        try:
            rest_ids = list(set([x.product_id.variant_seller_ids[0].name.id for x in sale_order_lines]))
        except:
            # A restaurant should not confirm any item if the item it tries to confirm does not have a vendor 
            return {"status":False}
        
        #A restaurant should not confirm any items if it tries to confirm an item from another restaurant
        if len(rest_ids) > 1:
            return {"status":False}

        #A restaurant should not confirm an item where he isn't the vendor
        if not rest_ids[0]  == restaurant.id:
            return {"status":False}

        #A restaurant should not confirm any item in a single call where the item ids belong to multiple orders
        if len(sale_order_ids) > 1:
            return {"status":False}
        
        #And after i go all Ten Commandments on this method, write processed=true to the valid records
        sale_order_lines.sudo().write({'order_processed':True})
        return {"status":True}
            

    @http.route('/restaurant/currentOrders', type='json', auth='user', methods=['POST'], csrf=False)
    def getCurrentOrders(self, **args):
        user = request.env.user
        restaurant = user.partner_id

        if not restaurant.supplier:
            return {"status":False}

        # Get all sale order lines where the sale order is 'sale' and the order line wasn't processed
        all_items = request.env['sale.order.line'].sudo().search(
            [('product_id.variant_seller_ids','!=',False),
            ('order_id.state','=','sale'),
            ('order_processed','=',False)]          
        )

        my_active_orders = [x for x in all_items if x.product_id.variant_seller_ids[0].name.id == restaurant.id]

        #Sort and group them by the sale order
        key = lambda rec: rec.order_id
        my_active_orders.sort(key= key)

        grouped = [{
            "sale_order":x[0].name,
            "recipient":x[0].partner_shipping_id.name,
            "time":x[0].confirmation_date.astimezone(pytz.timezone('America/Port_of_Spain')).strftime(DATETIME_FORMAT),
            "recipient_address":{
                "street":x[0].partner_shipping_id.street,
                "street2":x[0].partner_shipping_id.street2,
                "city":x[0].partner_shipping_id.city
            },
            "order_lines":[ 
                {
                    "id":y.id,
                    "confirm_time":y.order_processed_time.astimezone(pytz.timezone('America/Port_of_Spain')).strftime(DATETIME_FORMAT) if y.order_processed_time else "",
                    "name":y.product_id.product_tmpl_id.name,
                    "quantity":y.product_uom_qty,
                    "image":y.product_id.image_small if y.product_id.image_small else restaurant.image_small,
                    "price":y.price_total,
                    "attributes":[{
                        "name": z.attribute_id.name,
                        "value": z  .name
                    } for z in y.product_id.attribute_value_ids]

                } for y in x[1]]
        }  
        for x in itertools.groupby(my_active_orders, key=key)]

        return {"status":True, "data":grouped}

    #This is the same code as above except with the "order_processed" = True
    @http.route('/restaurant/archivedOrders', type='json', auth='user', methods=['POST'], csrf=False)
    def getArchivedOrders(self, **args):
        user = request.env.user
        restaurant = user.partner_id

        if not restaurant.supplier:
            return {"status":False}

        # Get all sale order lines where the sale order is 'sale' and the order line wasn't processed
        all_items = request.env['sale.order.line'].sudo().search(
            [('product_id.variant_seller_ids','!=',False),
            ('order_id.state','=','sale'),
            ('order_processed','=',True)]          
        )

        my_active_orders = [x for x in all_items if x.product_id.variant_seller_ids[0].name.id == restaurant.id]

        #Sort and group them by the sale order
        key = lambda rec: rec.order_id
        my_active_orders.sort(key= key)

        grouped = [{
            "sale_order":x[0].name,
            "recipient":x[0].partner_shipping_id.name,
            "time":x[0].confirmation_date.astimezone(pytz.timezone('America/Port_of_Spain')).strftime(DATETIME_FORMAT),
            "recipient_address":{
                "street":x[0].partner_shipping_id.street,
                "street2":x[0].partner_shipping_id.street2,
                "city":x[0].partner_shipping_id.city
            },
            "order_lines":[ 
                {
                    "id":y.id,
                    "confirm_time":y.order_processed_time.astimezone(pytz.timezone('America/Port_of_Spain')).strftime(DATETIME_FORMAT) if y.order_processed_time else "",
                    "name":y.product_id.product_tmpl_id.name,
                    "quantity":y.product_uom_qty,
                    "image":y.product_id.image_small if y.product_id.image_small else restaurant.image_small,
                    "price":y.price_total,
                    "attributes":[{
                        "name": z.attribute_id.name,
                        "value": z  .name
                    } for z in y.product_id.attribute_value_ids]

                } for y in x[1]]
        }  
        for x in itertools.groupby(my_active_orders, key=key)]

        return {"status":True, "data":grouped}
