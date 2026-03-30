import 'package:ezeatsdrivers/bloc/drawer_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:flutter/material.dart';
class DriverDetailDrawer extends StatefulWidget {
  @override
  _DriverDetailDrawer createState() => _DriverDetailDrawer();
}

class _DriverDetailDrawer extends State<DriverDetailDrawer> {
  bool showUserDetails = false;
  var drawerBloc;

  _DriverDetailDrawer(){
    this.drawerBloc = DrawerBloc();
  }

  Widget _buildDrawerList() {
    return ListView(
      children: <Widget>[
//        ListTile(
//          title: Text(
//            "Delivery Request",
//            style: drawerTextStyles(),
//          ),
//          leading: Icon(
//            Icons.favorite,
//            color: Colors.white,
//          ),
//          onTap: () {
//            Navigator.pushNamed(context, RoutePaths.DeliveryRequest);
//          },
//        ),
         ListTile(
          title: Text(
            "My Deliveries",
            style: drawerTextStyles(),
          ),
          leading: Icon(
            Icons.favorite,
            color: Colors.white,
          ),
          onTap: () {
            Navigator.pushNamed(context, RoutePaths.Deliveries);
          },
        ),
        ListTile(
          title: Text(
            "Earnings",
            style: drawerTextStyles(),
          ),
          leading: Icon(
            Icons.check_circle_outline,
            color: Colors.white,
          ),
          onTap: () {
            Navigator.pushNamed(context, RoutePaths.Earnings);
          },
        ),
       ListTile(
         title: Text(
           "Wallet",
           style: drawerTextStyles(),
         ),
         leading: Icon(
           Icons.attach_money,
           color: Colors.white,
         ),
         onTap: () {
           Navigator.pushNamed(context, RoutePaths.Wallet);
         },
       ),
        ListTile(
          title: Text(
            "Settings",
            style: drawerTextStyles(),
          ),
          leading: Icon(
            Icons.settings,
            color: Colors.white,
          ),
          onTap: () {
            Navigator.pushNamed(context, RoutePaths.Settings);
          },
        ),
      ],
    );
  }

  Widget _buildUserDetail() {
//    User user = Provider.of<User>(context);
    return Container(
      child: ListView(
        children: [
          ListTile(
            title: Text(
              "Log Out",
              style: drawerTextStyles(),
            ),
            leading: Icon(
              Icons.power_settings_new,
              color: Colors.white,
            ),
            onTap: () async {
//              user.clearUser();
//              Provider.of<Api>(context).clearSession();
              await Navigator.of(context).pushNamedAndRemoveUntil(
                  RoutePaths.Login, (Route<dynamic> route) => false);
            },
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(children: [
        UserAccountsDrawerHeader(
          margin: EdgeInsets.only(bottom: 0),
          decoration: BoxDecoration(
            color: Theme.of(context).accentColor,
          ),
          currentAccountPicture: FutureBuilder(
            future: drawerBloc.getImage(),
            builder: (BuildContext context, AsyncSnapshot snapshot) {
              if (snapshot.hasData && snapshot.connectionState == ConnectionState.done)
                return CircleAvatar(
                  radius: 40.0,
                  backgroundColor: Colors.red,
                  backgroundImage: snapshot.data,
                );
              return CircularProgressIndicator();
            },
          ),
          accountName: StreamBuilder(
            stream: drawerBloc.name,
            builder: (context, snapshot) => Text(snapshot.hasData? snapshot.data: "Loading..."),
          ),
          accountEmail: StreamBuilder(
            stream: drawerBloc.email,
            builder: (context, snapshot) => Text(snapshot.hasData? snapshot.data: "Loading...")
          ),
          onDetailsPressed: () {
            setState(() {
              showUserDetails = !showUserDetails;
            });
          },
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: showUserDetails ? _buildUserDetail() : _buildDrawerList(),
          ),
        )
      ]),
    );
  }
}
