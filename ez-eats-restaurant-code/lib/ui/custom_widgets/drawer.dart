import 'package:ezeatsrestaurant/bloc/drawer_bloc.dart';
import 'package:ezeatsrestaurant/helper/app_contstants.dart';
import 'package:ezeatsrestaurant/helper/styles.dart';
import 'package:flutter/material.dart';
class RestaurantDrawer extends StatefulWidget {
  @override
  _DriverDetailDrawer createState() => _DriverDetailDrawer();

}

class _DriverDetailDrawer extends State<RestaurantDrawer> {
  bool showUserDetails = false;
  var drawerBloc;

  _DriverDetailDrawer(){
    this.drawerBloc = DrawerBloc();
  }

  Widget _buildDrawerList() {
    return ListView(
      children: <Widget>[
        ListTile(
          title: Text(
            "Archived Orders",
            style: drawerTextStyles(),
          ),
          leading: Icon(
            Icons.list,
            color: Colors.white,
          ),
          onTap: () {
            Navigator.of(context).pop(true);
            Navigator.pushNamed(context, RoutePaths.ArchivedOrder);
          },
        ),
      ],
    );
  }

  Widget _buildUserDetail() {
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
              await drawerBloc.logout();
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
