# -*- coding: utf-8 -*-
# Part of Odoo. See LICENSE file for full copyright and licensing details.

from odoo import models, fields, api, _
import logging
_logger = logging.getLogger(__name__)


class SaleOrder(models.Model):
    _inherit = 'sale.order'

    driver_selection_ids = fields.One2many(string=u'Driver selection',
                                           comodel_name='driver.selection',
                                           inverse_name='sale_order_id',
                                           )
    
    radius_meters = fields.Integer(string=u'Radius meters')
    
    notify_state = fields.Selection(string=u'Notify state',
                                    selection=[('draft', 'Not Notified'),
                                               ('stage1', '1st Notification'),
                                               ('stage2', '2nd Notification'),
                                               ('stage3', 'Neglegent'),
                                               ('accept', 'Accepted'),
                                               ('reject', 'Rejected')
                                               ],
                                    default='draft'
                                    )
    
    deposit_accepted = fields.Boolean(
        string=u'Deposit accepted',
        default = False
    )
    # Keeping it simple for now but may need to look into this in phase 2
    # deposit_state = fields.Selection(string=u'Deposit state',
    #     selection=[('none', 'No Deposit Made'),
    #                 ('pending', 'Pending Approval'),
    #                 ('verified', 'Deposit Verified'),
    #                 ('reject', 'Rejected')
    #                 ],
    #     default='none'
    #     )

    deposit_image = fields.Binary("Deposit Photo", attachment=True,)  

    
    @api.multi
    def get_drivers_within(self):
        def get_long_lat(self):
            if self.order_line and self.order_line[0].product_id.variant_seller_ids:
                latitude = self.order_line[0].product_id.variant_seller_ids[0].name.partner_latitude
            if self.order_line and self.order_line[0].product_id.variant_seller_ids:
                longitude = self.order_line[0].product_id.variant_seller_ids[0].name.partner_longitude
            return (longitude, latitude)
        vendor_location = get_long_lat(self)
        sql = """
                select  
                    res_users.id as driver_id,
                    ST_Distance(
                        ST_SetSRID(ST_MakePoint(partner_longitude, partner_latitude),4326), 
                        ST_SetSRID(ST_GeogFromText('POINT({long} {lat})'), 4326)
                    ) as distance
                from 
                    res_partner
                inner join
                    res_users
                on 
                    res_partner.id=res_users.partner_id
                inner join
                    hr_employee
                on
                    hr_employee.user_id = res_users.id
                inner join
                    hr_job
                on
                    hr_employee.job_id = hr_job.id
                where 
                    ST_Distance(
                        ST_SetSRID(ST_MakePoint(partner_longitude, partner_latitude),4326), 
                        ST_SetSRID(ST_GeogFromText('POINT({long} {lat})'), 4326)
                    )<={distance}
                and
                    hr_job.is_driver = true
                ORDER BY 
                    ST_Distance(
                        ST_SetSRID(ST_MakePoint(partner_longitude, partner_latitude),4326), 
                        ST_SetSRID(ST_GeogFromText('POINT({long} {lat})'), 4326),
                        true
                    )
                asc;
            """
        if self.driver_selection_ids:
            sql = """
                    select  
                        res_users.id as driver_id,
                        ST_Distance(
                            ST_SetSRID(ST_MakePoint(partner_longitude, partner_latitude),4326), 
                            ST_SetSRID(ST_GeogFromText('POINT({long} {lat})'), 4326)
                        ) as distance
                    from 
                        res_partner
                    inner join
                        res_users
                    on 
                        res_partner.id=res_users.partner_id
                    inner join
                        hr_employee
                    on
                        hr_employee.user_id = res_users.id
                    inner join
                        hr_job
                    on
                        hr_employee.job_id = hr_job.id
                    where 
                        ST_Distance(
                            ST_SetSRID(ST_MakePoint(partner_longitude, partner_latitude),4326), 
                            ST_SetSRID(ST_GeogFromText('POINT({long} {lat})'), 4326)
                        )<={distance}
                    and
                        hr_job.is_driver = true
                    and
                        res_users.id not in {ids}
                    ORDER BY 
                        ST_Distance(
                            ST_SetSRID(ST_MakePoint(partner_longitude, partner_latitude),4326), 
                            ST_SetSRID(ST_GeogFromText('POINT({long} {lat})'), 4326),
                            true
                        )
                    asc;
                """
            partner_ids = [
                rec.driver_id.id for rec in self.driver_selection_ids]
            new_sql = sql.format(
                long=vendor_location[0],
                lat=vendor_location[1],
                distance=self.radius_meters,
                ids = str(tuple(partner_ids)) if len(partner_ids) > 1 else str.format('({})',partner_ids[0])
            )
        else:
            new_sql = sql.format(
                long=vendor_location[0],
                lat=vendor_location[1],
                distance=self.radius_meters
            )
        self._cr.execute(new_sql)

        new_records = []
        for row in self._cr.fetchall():
            _logger.info('%s', ((0, 0, {
                'sale_order_id': self.id,
                'driver_id': row[0],
                'distance': row[1],
                'notify_state': 'draft'
            })))
            new_records.append((0, 0, {
                'sale_order_id': self.id,
                'driver_id': row[0],
                'distance': row[1],
                'notify_state': 'draft'
            }))

        self.write({'driver_selection_ids': new_records})

    @api.multi
    def send_driver_delivery_available(self):
        stage_map = {
            'draft' : 'stage1',
            'stage1': 'stage2',
            'stage2': 'stage3'
            }
        sale_orders = self.env['sale.order'].search([
            ('driver_selection_ids','!=',False),
            ('state','=','sale'),
            ('notify_state','!=','accept')
            ])
        # for each active order that has drivers and has not been accepted
        for sale_order in sale_orders:
            found_driver = False
            # loop through the drivers list 
            for driver in sale_order.driver_selection_ids:
                # if the driver line is equal to the sale order state
                if driver.notify_state==sale_order.notify_state:
                    # then notify this driver and
                    driver.driver_id.pushNotification('New Delivery','A new delivery is available for you',f'{sale_order.id}')
                    # set his stage to the next level
                    driver.notify_state=stage_map[sale_order.notify_state]
                    # mark the flag as having found a driver
                    found_driver=True
                    # stop looking throught the drivers
                    break

            # if we have not found the driver and the sale order has reached stage2
            if not found_driver and sale_order.notify_state in ['stage2']:
                # then reset the sale order state to the begining
                sale_order.notify_state='draft'
                # mark everyone other than those who rejected
                # the order as neglecting the order
                sale_order.driver_selection_ids.filtered(lambda r: r.notify_state != 'reject').write({'notify_state':'stage3'})
                # add another 30 meters
                sale_order.radius_meters += 30
                # Add new drivers (hopefully) to the list
                sale_order.get_drivers_within()

            # if we have not found a driver and the sale order are in the next two stages
            elif not found_driver and sale_order.notify_state in ['draft','stage1']:
                # move the sale order to the next stage
                sale_order.notify_state=stage_map[sale_order.notify_state]
        
