# -*- coding: utf-8 -*-
import odoo.http as http
from odoo.http import request
import logging
_logger = logging.getLogger(__name__)
import json
import googlemaps
from datetime import datetime
import polyline
from geopy import distance

gmaps = googlemaps.Client(key='AIzaSyB3zfPjcOResIqXp7ckQ_zlfS4AZ_gt-Rk')

class DriverDetails(http.Controller):

    
    @http.route('/driver/login', type='json', auth='user', methods=['POST'], csrf=False)
    def loginDriver(self, **args):
        user = request.env.user
        job = request.env['hr.employee'].sudo().search([('user_id','=',user.id), ('job_id.is_driver','=',True)])
        return {"status": bool(job.id)}   


    @http.route('/driver/state', type='json', auth='user', methods=['POST'], csrf=False)
    def setStatus(self, **args):
        # Get the parameters
        arg_status = args.get('status')

        user = request.env.user
        user.driver_state = arg_status

        return {"status":True}
    
    @http.route('/driver/location', type='json', auth='user', methods=['POST'], csrf=False)
    def updateDriverLocation(self, **args):
        lat = args.get('latitude')
        long = args.get('longitude')
        partner = request.env.user.partner_id
        partner_id = partner.id

        # Add the gps record to the history table
        rec = request.env['driver.location.history'].create({
        'partner_id' : partner_id,
        'latitude' : lat,
        'longitude' : long
        })

        # Update the user's current location fields
        partner.partner_latitude = lat
        partner.partner_longitude = long
          
    @http.route('/driver/reject', type='json', auth='user', methods=['POST'], csrf=False)
    def rejectDelivery(self, **args):
        sale_order_id = args.get('sale_order_id')
        sale_order = request.env['sale.order'].sudo().browse(sale_order_id)
        drivers = sale_order.driver_selection_ids
        for driver in drivers:
            if driver.driver_id.id == request.env.uid:
                driver.notify_state = 'reject'


    @http.route('/driver/accept', type='json', auth='user', methods=['POST'], csrf=False)
    def acceptDelivery(self, **args):
        res = True
        # Get the parameters
        order_id = args.get('id')
        sale_order = request.env['sale.order'].browse(order_id)
        if not sale_order.user_id.id:
            sale_order.user_id = request.env.user

            drivers = sale_order.driver_selection_ids
            for driver in drivers:
                if driver.driver_id.id == request.env.uid:
                    driver.notify_state = 'accept'

        else:
            res=False

        return {"status":res}
        
    @http.route('/driver/confirmPickup', type='json', auth='user', methods=['POST'], csrf=False)
    def confirmPickup(self, **args):
        res = True
        # Get the parameters
        ids = args.get('ids')
        sale_order_lines = request.env['sale.order.line'].search([('id','in',ids)])
        for rec in sale_order_lines:
            rec.qty_delivered = rec.product_uom_qty

        return {"status":True}






    @http.route('/driver/confirmDelivery', type='json', auth='user', methods=['POST'], csrf=False)
    def confirmDelivery(self, **args):
        res = True
        sale_order = request.env['sale.order'].search([('user_id','=',request.env.user.id),('state','=','sale')])[0]
        wizard = sale_order.picking_ids.button_validate()
        immediate_transfer = request.env[wizard['res_model']].browse(wizard['res_id'])
        immediate_transfer.process()
        sale_order.action_done()
        return {"status":res}
    
    @http.route('/driver/route', type='json', auth='user', methods=['POST'], csrf=False)
    def getRoute(self, **args):
        # Get driver current sale order
        sale_order = request.env['sale.order'].search([('user_id','=',request.env.user.id),('state','=','sale')])[0]

        # request.env.user.partner_id.partner_latitude = 10.43287
        # request.env.user.partner_id.partner_longitude =  -61.44559x   

        # Get all sale order line items for that order
        ids = sale_order.order_line

        # For orders who haven't been picked up yet, get the lat longs of the vendors
        order_waypoints = [{
            "name":x.product_id.seller_ids[0].name.name,
            "id":x.product_id.seller_ids[0].name.id,
            "lat_lng":(x.product_id.seller_ids[0].name.partner_latitude,x.product_id.seller_ids[0].name.partner_longitude)
        } for x in ids if x.qty_delivered < x.product_uom_qty]

        #Get user's current coordinates
        start_coords = (request.env.user.partner_id.partner_latitude,request.env.user.partner_id.partner_longitude)

        # Get directions to next point
        # If there are still orders to pick up, the next point is the next closest restaurant to the driver
        # Else the next point is the user's house

        # Default end to user's location
        end_coords = (sale_order.partner_shipping_id.partner_latitude,sale_order.partner_shipping_id.partner_longitude)
        end_name = sale_order.partner_shipping_id.name
        end_id = -1 
        shortest_distance = 99999
        pickups = []

        if order_waypoints:
            for rec in order_waypoints:
                dist = distance.distance(start_coords, rec['lat_lng']).km 
                if dist < shortest_distance:
                    end_coords = rec['lat_lng']
                    end_name = rec["name"]
                    end_id = rec['id']
                    shortest_distance = dist
            pickups = [x.id for x in ids if x.product_id.seller_ids[0].name.id == end_id]

        directions_result = gmaps.directions(origin=start_coords,
                                        destination = end_coords,
                                        departure_time= datetime.now())
        _logger.error(directions_result)
        return {
            "status":True, 
            "order_name":sale_order.name,
            "name":end_name, 
            "partner_id":end_id,
            "end_coords":end_coords,
            "phone":sale_order.partner_shipping_id.phone,
            "pickup_ids": pickups,
            "recipient_address":{
                "name":sale_order.partner_shipping_id.name,
                "street":sale_order.partner_shipping_id.street,
                "street2":sale_order.partner_shipping_id.street2,
                "city":sale_order.partner_shipping_id.city
            },
            "points": polyline.decode(directions_result[0]['overview_polyline']['points']) if directions_result else []
            } 