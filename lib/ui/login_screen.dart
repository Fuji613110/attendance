// import 'package:awesome_notifications_fcm/awesome_notifications_fcm.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:attendance/bloc/login/login_bloc.dart';
import 'package:attendance/config/endpoint.dart';
import 'package:attendance/database/database_helper.dart';
import 'package:attendance/utils/toast_util.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:attendance/config/about.dart';
import 'package:fluttertoast/fluttertoast.dart';

// bool _saving = false;

final LoginBloc _loginBloc = LoginBloc();
CancelToken apiToken = CancelToken();

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  void initState() {
    deleteToken();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  RefreshController _refreshController =
  RefreshController(initialRefresh: false);

  void _onRefresh() async {
    await Future.delayed(Duration(milliseconds: 1000));

    _refreshController.refreshCompleted();
  }

  void _onLoading() async {
    await Future.delayed(Duration(milliseconds: 1000));

    _refreshController.loadComplete();
  }

  var usernameController = TextEditingController();
  var passwordController = TextEditingController();

  String username = '';
  String password = '';

  savePref(
      String username, String userID, String pass, String departmentId, String departmentName, String fcmToken) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    setState(() {
      pref.setString('username', username);
      pref.setString('userID', userID);
      pref.setString('password', pass);
      pref.setString('departmentId', departmentId);
      pref.setString('departmentName', departmentName);
      pref.setString('fcmToken', fcmToken);
      pref.setString('id_shift', '1');
    });
  }


  Future<void> prosesLogin() async {
    if (usernameController.text != '' && passwordController.text != '') {
      String ip;
      final dbHelper = DatabaseHelper.instance;
      final allRows = await dbHelper.queryAllRows();

      if (allRows.length != 0) {
        allRows.forEach((row) => print(row));
        ip = allRows[0]['ip_address'];
      } else {
        ip = Endpoint.baseUrl;
      }

      // print('ip: ${ip}');

      // var firebaseAppToken = await AwesomeNotificationsFcm().requestFirebaseAppToken();
      // print('login token: $firebaseAppToken');

      _loginBloc.add(LoadLogin());

      _loginBloc.add(CheckAuth(
          ip: ip,
          username: usernameController.text,
          password: passwordController.text,
          fcmToken: '',
          apiToken: apiToken));
    } else {
      ToastUtils.show("Please Input All Fields");
    }
  }

  String version = About.version;

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      enablePullDown: true,
      enablePullUp: false,
      header: WaterDropMaterialHeader(),
      controller: _refreshController,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      child: Scaffold(
        body:
          Stack(
            fit: StackFit.expand,
            children: [
              /// Background image
              Image.asset(
                "assets/background/bg-potrait-2.jpg",
                fit: BoxFit.cover,
              ),
              /// Dark gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.75),
                      Colors.black.withOpacity(0.35),
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
              /// Main content
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /// Logo bulat
                      ClipOval(
                        // child: Image.asset(
                        //   "assets/logo/logo-light.svg",
                        //   height: 110,
                        //   width: 110,
                        //   fit: BoxFit.cover,
                        // ),
                        child: SvgPicture.asset(
                          "assets/logo/logo-light.svg",
                          height: 110,
                          width: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 18),

                      /// Title
                      const Text(
                        "My Attendance",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 40),

                      /// Glassmorphism Card
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            /// Username
                            TextField(
                              controller: usernameController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.person, color: Colors.white),
                                labelText: "Username",
                                labelStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.05),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            /// Password
                            TextField(
                              controller: passwordController,
                              obscureText: true,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock, color: Colors.white),
                                labelText: "Password",
                                labelStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.05),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            /// Gradient Login Button
                            // SizedBox(
                            //   width: double.infinity,
                            //   child: ElevatedButton(
                            //     onPressed: prosesLogin,
                            //     style: ElevatedButton.styleFrom(
                            //       padding: EdgeInsets.zero,
                            //       shape: RoundedRectangleBorder(
                            //         borderRadius: BorderRadius.circular(12),
                            //       ),
                            //       backgroundColor: Colors.transparent,
                            //       shadowColor: Colors.transparent,
                            //     ),
                            //     child: Ink(
                            //       decoration: BoxDecoration(
                            //         gradient: const LinearGradient(
                            //           colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
                            //           begin: Alignment.centerLeft,
                            //           end: Alignment.centerRight,
                            //         ),
                            //         borderRadius: BorderRadius.circular(12),
                            //       ),
                            //       child: Container(
                            //         alignment: Alignment.center,
                            //         padding: const EdgeInsets.symmetric(vertical: 14),
                            //         child: const Text(
                            //           "Login",
                            //           style: TextStyle(
                            //             fontSize: 18,
                            //             fontWeight: FontWeight.bold,
                            //             color: Colors.white,
                            //           ),
                            //         ),
                            //       ),
                            //     ),
                            //   ),
                            // ),
                            _buttonLogin(context)
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// Optional: Forgot password
                      // TextButton(
                      //   onPressed: () {},
                      //   child: const Text(
                      //     "Lupa password?",
                      //     style: TextStyle(color: Colors.white70),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            ],
          ),

        // SingleChildScrollView(
        //   child: Column(
        //     children: <Widget>[
        //       Padding(
        //         padding: EdgeInsets.only(left: 20, right: 20, top: 30),
        //         child: Column(
        //           children: <Widget>[
        //             _username(context),
        //             _password(context),
        //             _buttonLogin(context),
        //           ],
        //         ),
        //       )
        //     ],
        //   ),
        // ),
      ),
    );
  }

  Widget _username(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: TextFormField(
        controller: usernameController,
        validator: (value) => "Username harus diisi",
        onSaved: (value) {
          username = value!;
        },
        key: Key('username'),
        decoration: InputDecoration(
            hintText: 'username',
            labelText: 'username',
            labelStyle: TextStyle(color: Colors.red[900]),
            enabledBorder:
            UnderlineInputBorder(borderSide: BorderSide(color: Colors.red)),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.red))),
        style: TextStyle(
          fontSize: 20.0,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _password(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: TextFormField(
          controller: passwordController,
          onSaved: (value) {
            password = value!;
          },
          key: Key('password'),
          decoration: InputDecoration(
              hintText: 'password',
              labelText: 'password',
              labelStyle: TextStyle(color: Colors.red[900]),
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red)),
              focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red))),
          style: TextStyle(fontSize: 20.0, color: Colors.black),
          obscureText: true),
    );
  }

  Widget _buttonLogin(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      bloc: _loginBloc,
      listener: (context, state) {
        switch (state.status) {
          case LoginStatus.success:
            Fluttertoast.showToast(
              msg: state.message,
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.TOP,
              timeInSecForIosWeb: 1,
              backgroundColor: Colors.blue,
              textColor: Colors.white,
            );
            Navigator.pop(context); // tutup loading
            savePref(
              usernameController.text.toString(),
              state.userId,
              passwordController.text,
              state.departmentId,
              state.departmentName,
              state.fcmToken,
            );
            Future.delayed(const Duration(milliseconds: 500), () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                "/navigation",
                    (Route<dynamic> routes) => false,
              );
            });
            break;

          case LoginStatus.failure:
            ToastUtils.show(state.message);
            Navigator.pop(context); // tutup loading
            break;

          case LoginStatus.loading:
            showProgressDialog(context);
            break;

          default:
            Navigator.pop(context);
            break;
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: BlocBuilder<LoginBloc, LoginState>(
          bloc: _loginBloc,
          builder: (context, state) {
            return SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: prosesLogin,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }


  Future showProgressDialog(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(
            valueColor: new AlwaysStoppedAnimation<Color>(Colors.red),
          ),
        );
      },
    );
  }
}

void deleteToken() async {
  // var deleteToken = await AwesomeNotificationsFcm().deleteToken();
  // print('deleteToken $deleteToken');
}