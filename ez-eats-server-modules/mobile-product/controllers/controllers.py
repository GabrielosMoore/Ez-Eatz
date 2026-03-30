# -*- coding: utf-8 -*-
import odoo.http as http
from odoo.http import request
import logging
_logger = logging.getLogger(__name__)
import json

#[9:24 PM, 8/21/2019] Stefan Lander: I think a base price should be $15 then charge $1 per minute and $1.50 per km
BASE_PRICE = 15
PER_KM = 1.5

class MobileProduct(http.Controller):
    # normal exclusions are deprecated and "_get_own_attribute_exclusions"  is the new way of finding 
    @http.route('/mobile-product/getExcludedList', type='json', auth='user', methods=['POST'])
    def getExcludedList(self, **args):
        request_id = args.get('id')
        _logger.info("request id = %s " % (str(request_id)))
        
        product_template = request.env['product.template'].browse(int(request_id))
        return product_template._get_own_attribute_exclusions()
    
    # I will send back the id of product_product for the given 
    # product_template_id and the selection chosen 
    @http.route('/mobile-product/getProdFromTemp', type='json', auth='user', methods=['POST'])
    def getProdFromCombination(self, **args):
        prod_tmpl_id = args.get('id')
        prod_tmpl_attrib_val_ids = args.get('template_ids')
        
        product_template = request.env['product.template'].browse(int(prod_tmpl_id))
        ptav_recset = request.env['product.template.attribute.value'].search([('id','in',prod_tmpl_attrib_val_ids)])
        product_product = product_template._get_variant_for_combination(ptav_recset)
        if product_product:
            return product_product.id 
        return -1

    @http.route('/mobile-product/getDeliveryCost', type='json', auth='user', methods=['POST'], csrf=False)
    def getDeliveryCost(self, **args):
        from geopy import distance
        #initial max should be 0 so so max distance can be calculated
        max_km = 0

        # Get the parameters
        cart_id = args.get('id')
        my_lat = args.get('lat')
        my_long = args.get('long')

        my_coords = (my_lat, my_long)

        #Get the cart
        cart = request.env['sale.order'].browse(int(cart_id))
        cart_items = cart.order_line

        #Get all items in cart
        for item in cart_items:
            #Get the latlong of the vendor
            partner_lat = item.product_id.seller_ids[0].name.partner_latitude
            partner_long = item.product_id.seller_ids[0].name.partner_longitude

            # Calculate the distance away in kilometres
            partner_coords = (partner_lat, partner_long)
            dist = distance.distance(my_coords, partner_coords).km

            # Since this location is as the crow flies, Trinidad from Icacos to Toco is 142KM, so we're ignoring distances > 150 to take into account bad data entry
            if dist < 150:
                if (dist > max_km):
                    max_km = dist

        return BASE_PRICE + max_km * PER_KM
        
    @http.route('/mobile-product/confirmcart', type='json', auth='user', methods=['POST'], csrf=False)
    def confirmCart(self, **args):
        # Get the parameters
        my_lat = args.get('lat')
        my_long = args.get('lon')
        
        partner_id = request.env.user.partner_id


        #Get the cart
        cart = request.env['sale.order'].sudo().search([('state','=','draft'),('partner_id.id','=',partner_id.id)])

        _logger.error(f"Confirming cart {cart.id}")

        if not cart.id:
            return False

        cart_id = cart.id
       
        
        #Change the address if necessary
        add1 = args.get('address1')
        add2 = args.get('address2')
        city = args.get('city')
        lat = args.get('lat')
        lon = args.get('lon')

        partner_lat = partner_id.partner_latitude
        partner_long = partner_id.partner_longitude

        if add1:
            _logger.error(add1)
            cart.partner_shipping_id.street = add1
        if add2:
            _logger.error(add2)
            cart.partner_shipping_id.street2 = add2
        if city:
            _logger.error(city)
            cart.partner_shipping_id.city = city
        if lat:
            partner_lat = lat
            cart.partner_shipping_id.partner_latitude = lat
        if lon:
            partner_long = lon
            cart.partner_shipping_id.partner_longitude = lon

        cost = self.getDeliveryCost(id = cart_id, lat = partner_lat, long=partner_long)

        cart.delivery_price = cost

        # confirm the cart 
        cart.action_confirm()
        
        return True

    @http.route('/mobile-product/getMyOrders', type='json', auth='user', methods=['POST'], csrf=False)
    def getMyOrders(self, **args):
        orders= []

        user = request.env.user
        
        users_order_history = request.env['sale.order'].sudo().search([('partner_id', '=', user.partner_id.id), ('state','!=','draft')])
        
        for sale_order in users_order_history:
            item_list = []
            print(sale_order.order_line)
            for order_line in sale_order.order_line:
                vendor = "Unknown"
                try:
                    vendor = order_line.product_id.seller_ids[0].name.name
                except:
                    vendor = "Unknown"

                item_list.append({
                    'name':order_line.product_id.name,
                    'vendor':vendor,
                    'quantity':order_line.product_uom_qty,
                    'image':order_line.product_id.image_medium if order_line.product_id.image_medium else ""
                })
            orders.append({
                'order_id': sale_order.id,
                'in_progress': sale_order.state == 'sale',
                'data': item_list
            })
        return orders
        
    @http.route('/mobile-product/getDriverLocation', type='json', auth='user', methods=['POST'], csrf=False)
    def getDriverLocation(self, **args):
        cart_id = args.get('id')
        sale_order = request.env['sale.order'].browse(cart_id)
        user = request.env.user

        if sale_order.partner_id.user_id.id != user.id:
            return {'status': False}
        if sale_order.state !='sale':
            return {'status': False}

        if sale_order.user_id.id:
            return {'status':True, 'latitude':sale_order.user_id.partner_id.partner_latitude, 'longitude':sale_order.user_id.partner_id.partner_longitude}

        return {'status': True, 'latitude':0, 'longitude':0}