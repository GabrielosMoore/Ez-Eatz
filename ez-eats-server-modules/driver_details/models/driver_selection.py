
from odoo import models, fields, api, _


class DriverSelection(models.Model):
    """
    The notify_state workflow is as follows:
        Get Closest draft
        Notify them and move it to stage1
        rinse and repeat until all draft is done
        Get the closest stage 1
        Notify them and move it to stage 2
        rinse and repeat until all stage 1 is done
        if all reach stage 2 then mark them as neglected
        and get more people and start over
        Stop if accepted
        Leave out if rejected
    """

    _name = 'driver.selection'
    _description = u'Driver Selection'

    _rec_name = 'notify_state'
    _order = 'notify_state ASC'

    @api.multi
    @api.depends('sale_order_id', 'driver_id')
    def name_get(self):
        res = []
        for record in self:
            name = record.sale_order_id.name
            if record.driver_id:
                name = name + '-' + record.driver_id.name
            res.append((record.id, name))
        return res

    sale_order_id = fields.Many2one(string=u'Sale Order',
                                    comodel_name='sale.order',
                                    ondelete='set null',
                                    )

    driver_id = fields.Many2one(string=u'Driver',
                                comodel_name='res.users',
                                ondelete='set null',
                                )

    distance = fields.Float(string="Distance",
                            help="Holds the distance from the first line item vendor to the drivers current location at the point in time.",
                            )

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
