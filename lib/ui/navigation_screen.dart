import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:attendance/bloc/profile/profile_bloc.dart';
import 'package:attendance/config/endpoint.dart';
import 'package:attendance/config/about.dart';
import 'package:attendance/controller/ProfileController.dart';
import 'package:attendance/database/database_helper.dart';
import 'package:attendance/models/ProfileModel.dart';
import 'package:attendance/services/ApiService.dart';
import 'package:attendance/services/face_camera.dart';
import 'package:attendance/ui/screens/quiz_screen.dart';
import 'package:attendance/ui/screens/hris_screen.dart';
// import 'package:attendance/ui/widget/prodevBestEmployee.dart';
// import 'package:attendance/ui/widget/singleBestEmployee.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
// import 'PassParams.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:date_format/date_format.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:material_dialogs/material_dialogs.dart';
import 'package:material_dialogs/widgets/buttons/icon_button.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../utils/apps_color.dart';

import 'package:quickalert/quickalert.dart';


class NavigationScreen extends StatefulWidget {
  @override
  _NavigationScreenState createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {

  // ConnectivityResult _connectionStatus = ConnectivityResult.none;
  // final Connectivity _connectivity = Connectivity();
  // late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  ConnectivityResult? _connectionStatus;

  ApiServices services = ApiServices();
  CancelToken apiToken = CancelToken();

  String username = '';
  String password = '';
  String userID = '';
  String nama = '';
  String jabatan = '';
  String clockin = '--:--';
  String clockout = '--:--';
  String imageUrlIn = '';
  String imageUrlOut = '';
  String message = '';
  String _status = '';
  bool _isCheckin = false;
  bool statusPhoto = false;
  bool statusIcon = true;
  bool _visibleButton = true;
  bool _visibleButtonMargin = false;

  Color _colorButton = Colors.red;
  late Timer timer;

  String dateIn = '';
  String dateOut = '';
  String idShift = '';
  String shiftIn = '';
  String shiftOut = '';
  String shift = '';

  String date = new DateTime.now().toIso8601String().substring(0, 10);
  String _toolTip = "Check In";
  String photoProfile = '';

  String _timeString = '';
  String _hariTanggal = '';
  String departmentId = '';
  String departmentName = '';

  // String fcmTokenExist = '';
  String firebaseAppToken = '';

  String prevMonthName = '';

  int responseTime = 15;

  bool isShowSuccessCheckin = false;
  bool isShowSuccessCheckout = false;

  late bool isQuizPasses;

  String dateId = formatDate(DateTime.now(), [dd, '/', mm, '/', yy]);

  File? imageFile;

  bool isShowHariBesar = false;
  bool statusHariBesar = false;
  String title = '';
  String msg = '';
  String gif = '';
  bool hariBesar = false;

  String lokasiMasuk = '';
  String lokasiPulang = '';


  List<ProfileModel> productProfile = [];
  final ProfileBloc _profileBloc = ProfileBloc();

  RefreshController _refreshController =
  RefreshController(initialRefresh: false);

  final DateTime now = DateTime.now();
  final DateTime htNow = DateTime.now();

  String currentDate = "";
  String currentTime = "";
  bool localeReady = false; // tunggu locale siap

  int _selectedIndex = 0;
  double buttonSize = 280; // misalnya tinggi+lebar lingkaran

  @override
  void initState() {
    super.initState();

    initConnectivity();
    _onRefresh();

    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);


    _timeString = _formatDateTime(now).toString();
    _hariTanggal = _formatHariTanggal(now).toString();
    timer = Timer.periodic(Duration(seconds: 1), (Timer t) {

      _getTime();

      final String formattedHariTanggal = _formatHariTanggal(htNow).toString();

      _hariTanggal = formattedHariTanggal;
      // _timeString = formattedDateTime;
      // if (mounted) {
      //   setState(() {
      //     _timeString = formattedDateTime;
      //   });
      // }
    });

    _initDateTime();
  }

  _formatDateTime(DateTime dateTime) {
    return DateFormat('HH:mm:ss').format(dateTime);
  }

  void _getTime() {
    final DateTime now = DateTime.now();
    final String formattedDateTime = _formatDateTime(now);
    if(mounted){
      setState(() {
        _timeString = formattedDateTime;
      });
    }
  }

  _formatHariTanggal(DateTime dateTime) {
    return DateFormat('EEE, dd MMM yyyy').format(dateTime);
  }

  Future<void> _initDateTime() async {
    // beri jeda agar intl locale siap
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() {
      localeReady = true;
    });

    _updateDateTime();
    Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateDateTime();
    });
  }

  void _updateDateTime() {
    if (!localeReady) return;
    setState(() {
      currentDate = DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(DateTime.now());
      currentTime = DateFormat("HH:mm:ss").format(DateTime.now());
    });
  }

  void _onNavTap(int index) {
    if (index == 0) {
      // WebView Google
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(builder: (context) => const WebViewScreen()),
      // );

      goToHris(context);
    } else if (index == 1) {
      // Logout ke Login
      Navigator.pushReplacementNamed(context, "/login");
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> initConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();

      if (results.contains(ConnectivityResult.none)) {
        Navigator.pushReplacementNamed(context, "/no_connection");
      } else if (results.contains(ConnectivityResult.mobile)) {
        getPref();
      } else {
        getPref();
      }

      if (!mounted) return;
      return _updateConnectionStatus(results); // sudah list
    } on PlatformException catch (e) {
      print(e.toString());
    }
  }

  Future<void> _updateConnectionStatus(
    List<ConnectivityResult> results) async {
      final result =
      results.isNotEmpty ? results.first : ConnectivityResult.none;

      setState(() {
        _connectionStatus = result;
      });

      if (result == ConnectivityResult.none) {
        Navigator.pushReplacementNamed(context, "/no_connection");
      } else if (result == ConnectivityResult.mobile) {

          _profileBloc.add(InitialProfile());
          getPref();
          _onRefresh();

      } else {
        _profileBloc.add(InitialProfile());
        getPref();
        _onRefresh();
      }

    print("Connection status: $_connectionStatus");
  }

  Future<void> _onRefresh() async {
    await Future.delayed(Duration(milliseconds: 2000));
    _refreshController.refreshCompleted();
    _profileBloc.add(InitialProfile());
    ProfileController().getProfil(userID, date, _profileBloc, apiToken);
  }

  Future<void> _onLoading() async {
    await Future.delayed(Duration(milliseconds: 2000));

    _refreshController.loadComplete();
  }

  Future<void> getPref() async {

    // var requestToken = await AwesomeNotificationsFcm().requestFirebaseAppToken();
    // setState(() {
    //   firebaseAppToken = requestToken;
    // });
    // print('getPref() token: $firebaseAppToken');

    _profileBloc.add(InitialProfile());
    var pref = await SharedPreferences.getInstance();
    if (pref.getString('username') == null || pref.getString('username') == '') {
      // if (pref.getString('fcmToken') == null || pref.getString('fcmToken') == '') {
      //   print('getPref() fcmToken:  ${pref.getString('fcmToken')}');
      logout();
    } else {
      setState(() {
        username = pref.getString('username')!;
        password = pref.getString('password')!;
        userID = pref.getString('userID').toString();
        departmentId = pref.getString('departmentId').toString();
        departmentName = pref.getString('departmentName').toString();
      });

      print('departmentName $departmentName');

      ProfileController().getProfil(userID, date, _profileBloc, apiToken);
    }

    if (clockin.isEmpty) {
      clockin = "--:--";
    }

    if (clockout.isEmpty) {
      clockout = "--:--";
    }


    if (imageUrlIn == "-") {
      imageUrlIn = "";
    }
    if (imageUrlOut == "-") {
      imageUrlOut = "";
    }

    if (_status.isEmpty) {
      _status = "checkin";
    }
    precacheImage(AssetImage('assets/background/bg-potrait-3.jpg'), context);
    precacheImage(AssetImage('assets/logo/logo-1.png'), context);
  }

  Future<void> checkHolidays() async {
    String ip;
    final dbHelper = DatabaseHelper.instance;
    final allRows = await dbHelper.queryAllRows();

    if (allRows.length != 0) {
      allRows.forEach((row) => print(row));
      ip = allRows[0]['ip_address'];
    } else {
      ip = Endpoint.baseUrl;
    }

    var response = await services.checkHolidays(ip, userID);

    print('checkHolidays => ' + response.toString());
    if (response == null || response['status'] == false) {


      return null;
    } else {
      statusHariBesar = response['status'];
      // print(response['data']);
      if (statusHariBesar == true) {
        setState(() {
          hariBesar = true;
          title = response['title'];
          msg = response['message'];
          gif = response['gif'];
        });
        if (!isShowHariBesar) {
          showHariBesar(
              response['lottie'], response['title'], response['message']);
        }
      } else {
        setState(() {
          hariBesar = false;
        });

      }
    }
  }


  Future<void> setKondisi(state) async {
    setState(() {
      userID = state.userId;
      idShift = state.idShift;
      responseTime = state.responseTime;
    });
    // if (state.idShift != '3') {
      // Selain Security
      if (state.clockIn != dateId) {
        if (state.clockIn == "--:--") {
          setState(() {
            _isCheckin = false;
          });

          setState(() {
            statusPhoto = false;
            statusIcon = true;
            imageUrlIn = "";
            imageUrlOut = "";

            _colorButton = AppColors.backgroundThird;
            clockout = state.clockOut;
            clockin = state.clockIn;
            _visibleButton = true;
            _visibleButtonMargin = false;
            _status = "checkin";
            shift = state.shiftIn;
            _toolTip = "Check In";
            // lokasiMasuk = 'Lat: ' + state.clockinlatitude + ' Long: ' + state.clockinlongitude;
            //
            // print('SG: setKondisi lokasiMasuk ${lokasiMasuk}');

          });

          //kondisi belum checkin
        } else if (state.clockOut == "--:--") {
          if (_isCheckin == true) {
            setState(() {
              // _isCheckout = false;
            });
          }

          setState(() {
            clockin = state.clockIn;
            clockout = state.clockOut;
            statusPhoto = true;
            statusIcon = false;
            imageUrlIn = state.photoIn;

            _colorButton = Colors.deepOrange;
            _visibleButton = true;
            _visibleButtonMargin = false;
            _status = "checkout";
            _toolTip = "Check Out";

            // lokasiPulang = 'Lat: ' + state.clockoutlatitude + ' Long: ' + state.clockoutlongitude;
            // print('SG: setKondisi lokasiMasuk ${lokasiPulang}');

            shift = state.shiftOut;
          });
        } else {
          //kondisi sudah checkin & belum checkout
          if (state.clockIn != "--:--" && state.clockOut != "--:--") {
            //kondisi sudah checkin & sudah checkout
            setState(() {
              clockin = state.clockIn;
              clockout = state.clockOut;
              statusPhoto = true;
              statusIcon = false;
              imageUrlOut = state.photoIn;
              _colorButton = Colors.red;
              _visibleButton = false;
              _visibleButtonMargin = true;
              _status = "checkin";
              _toolTip = "Check In";
              shift = state.shiftIn;
            });
          }
        }
      }
    // } else {
    //   //KONDISI SIFT 3
    //
    //   if (state.clockIn == "--:--" && state.clockOut == "--:--") {
    //     setState(() {
    //       _isCheckin = false;
    //       // _isCheckout = false;
    //     });
    //
    //     setState(() {
    //       statusPhoto = false;
    //       statusIcon = true;
    //       imageUrl = "";
    //       _colorButton = Colors.red;
    //       clockout = state.clockOut;
    //       clockin = state.clockIn;
    //       _visibleButton = true;
    //       _status = "checkin";
    //       shift = state.shiftIn;
    //     });
    //
    //     //kondisi belum checkin
    //   } else if (state.clockIn != "--:--" && state.clockOut == "--:--") {
    //     if (_isCheckin == true) {
    //       setState(() {
    //         // _isCheckout = false;
    //       });
    //     }
    //
    //     setState(() {
    //       clockin = state.clockIn;
    //       clockout = state.clockOut;
    //       statusPhoto = true;
    //       statusIcon = false;
    //       imageUrl = state.photoIn;
    //       _colorButton = Colors.deepOrange;
    //       _visibleButton = true;
    //       _status = "checkout";
    //       shift = state.shiftOut;
    //     });
    //   } else if (dateOut != dateId) {
    //     //kondisi sudah checkin & belum checkout
    //     setState(() {
    //       clockin = state.clockIn;
    //       clockout = state.clockOut;
    //       dateOut = "";
    //       dateIn = "";
    //       statusPhoto = true;
    //       statusIcon = false;
    //       imageUrl = state.photoIn;
    //       _colorButton = Colors.red;
    //       _visibleButton = true;
    //       _status = "checkin";
    //       shift = state.shiftIn;
    //     });
    //   } else {
    //     //kondisi tanggal checkout tidak sama dengan tgl hari ini
    //     setState(() {
    //       statusPhoto = true;
    //       statusIcon = false;
    //       clockin = state.clockIn;
    //       clockout = state.clockOut;
    //       imageUrl = state.photoIn;
    //       _visibleButton = true;
    //       _status = "checkin";
    //       shift = state.shiftIn;
    //     });
    //   }
    // }

    // QUIZ
    setState(() {
      // state.quizRequired == "1"
      //     ? state.quizStatus == '1'
      //     ? isQuizPasses = true
      //     : isQuizPasses = false
      //     : isQuizPasses = true;
      isQuizPasses = true;
    });

    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setBool('isQuizPasses', isQuizPasses);

    print('state.quizRequired : ${state.quizRequired.toString()}');
    print('state.quizStatus : ${state.quizStatus.toString()}');
    print('isQuizPasses : ${isQuizPasses.toString()}');

  }

  Future<void> updateFcmToken(userId, firebaseAppToken, state) async {
    // showProgressDialog(context);
    String ip;
    final dbHelper = DatabaseHelper.instance;
    final allRows = await dbHelper.queryAllRows();

    if (allRows.length != 0) {
      allRows.forEach((row) => print(row));
      ip = allRows[0]['ip_address'];
    } else {
      ip = Endpoint.baseUrl;
    }

    // print(ip);

    var response = await services.updateFcmToken(ip, userId, firebaseAppToken, apiToken);
    print(response.toString());
    if(response['status'] == true){

    }

  }

  Future showProgressDialog(BuildContext loadContext) {
    return showDialog(
      context: loadContext,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
          ),
        );
      },
    );
  }

  Future<void> showSuccessDialog(context, status) async {
    String title = '';
    if (status == 'checkin') {
      title = "Check In Success ";
    } else {
      title = "Check Out Success ";
    }

    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.bottomSlide,
      title: title,
      btnOkOnPress: () {
        if (status == 'checkin') {
          setState(() {
            isShowSuccessCheckin = true;
          });
          checkHolidays();
        } else {
          setState(() {
            isShowSuccessCheckout = true;
          });


        }
      },
      dismissOnBackKeyPress: false,
      dismissOnTouchOutside: false,
    )..show();

  }

  Future<void> showHariBesar(lottie, title, message) async {
    isShowHariBesar = true;
    return Dialogs.materialDialog(
      color: Colors.white,
      msg: message,
      title: title,
      lottieBuilder: Lottie.network(
        Endpoint.urlLottie + lottie,
        fit: BoxFit.contain,
      ),
      context: context,
      actions: [
        IconsButton(
          onPressed: () {
            Navigator.of(context).pop();


          },
          text: '',
          iconData: Icons.done,
          color: Colors.blue,
          textStyle: TextStyle(color: Colors.white),
          iconColor: Colors.white,
        ),
      ],
    );
  }

  Future<void> showErrorDialog(context, status) async {
    String title = '';
    if (status == 'checkin') {
      title = "Check In Failed";
    } else {
      title = "Check Out Failed";
    }

    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: title,
      btnCancelOnPress: () {
        _profileBloc.add(InitialProfile());
        ProfileController().getProfil(userID, date, _profileBloc, apiToken);
      },
    )..show();
  }

  Future<void> logout() async {
    _profileBloc.add(InitialProfile());
    removePref();
    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pushNamedAndRemoveUntil(
          context, "/login", (Route<dynamic> routes) => false);
    });
  }

  Future<void> absen() async {
    Future.delayed(const Duration(microseconds: 2000), () {
      Navigator.pushNamedAndRemoveUntil(
          context, "/profile", (Route<dynamic> routes) => false);
    });
  }

  // Future<void> goToHR(context) async {
  //   Navigator.pushNamed(context, "/hrsystem",
  //       arguments: PassParams(username, password));
  // }

  Future<void> goToHris(context) async {
    print("SG Info: goToTrusmiverse call");
    String pwd = md5.convert(utf8.encode(password)).toString();


    try {
      final response = await services.trusmiverseLogin(username, pwd, apiToken);
      print("SG Info: goToTrusmiverse response: ${response}");

      print(jsonDecode(response.data)['link'].toString());
      String url = jsonDecode(response.data)['link'].toString();
      String token = jsonDecode(response.data)['token'].toString();
      Get.to(() => Trusmiverse(url: url, token: token));
      print("SG Info: goToTrusmiverse url: ${url}");
      print("SG Info: goToTrusmiverse token: ${token}");
      print("SG Info: goToTrusmiverse " + jsonDecode(response.data)['link'].toString());

    } catch (e) {
      print(e.toString());
      print("SG Info: goToTrusmiverse try: ${e.toString()}");

    }
  }



  Future<void> removePref() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    setState(() {
      pref.remove('fcmToken');
      pref.remove('username');
      pref.remove('password');
      pref.remove('clock_in');
      pref.remove('isQuizPasses');
    });

    // await AwesomeNotificationsFcm().deleteToken();

  }

  Future<void> checkStatus(userId) async {
    showProgressDialog(context);

    String ip;
    final dbHelper = DatabaseHelper.instance;
    final allRows = await dbHelper.queryAllRows();

    if (allRows.length != 0) {
      ip = allRows[0]['ip_address'];
    } else {
      ip = Endpoint.baseUrl;
    }

    try {
      var response = await services.checkStatus(ip, userID, responseTime);

      // print('responseTime = ' + responseTime.toString());

      if (response.data.aktif.isEmpty) {
        Future.delayed(const Duration(microseconds: 2000), () {
          Navigator.pushNamedAndRemoveUntil(
              context, "/no_connection", (Route<dynamic> routes) => false);
        });
      } else {
        Navigator.of(context, rootNavigator: true).pop(context);

        if (response.data.aktif == '1') {
          if (response.data.achive == true) {
            if (clockin != '--:--') {
              // if (isQuizPasses) {
                Get.to(FaceCameraWidget(statusCheckin: _status, userId: userID, idShift: idShift, shift: shift));
              // } else {
              //   _showQuiz();
              // }
            } else {
              // ProfileController().openCamera(_status, userID, date, idShift, shift, _profileBloc, apiToken);
              // Navigator.pushNamed(context, '/face_camera');
              Get.to(FaceCameraWidget(statusCheckin: _status, userId: userID, idShift: idShift, shift: shift));
            }
          } else {
            // AwesomeDialog(
            //   context: context,
            //   dialogType: DialogType.error,
            //   title: "Anda tidak bisa melakukan absen!",
            //   desc: response.data.message,
            //   btnOkText: "Kembali",
            //   btnOkOnPress: () {
            //     Future.delayed(const Duration(microseconds: 2000), () {
            //       Navigator.pushNamedAndRemoveUntil(
            //           context, "/profile", (Route<dynamic> routes) => false);
            //     });
            //   },
            // )..show();
            QuickAlert.show(
              context: context,
              type: QuickAlertType.error, // sama dengan DialogType.error
              title: "Anda tidak bisa melakukan absen!",
              text: response.data.message,              // sama dengan response.data.message
              confirmBtnText: "Kembali",
              confirmBtnColor: Colors.red,
              animType: QuickAlertAnimType.slideInDown,
              barrierDismissible: false,
              onConfirmBtnTap: () {
                // tutup dialog dulu
                Navigator.of(context).pop();

                // beri jeda kecil agar transisi mulus
                Future.delayed(const Duration(milliseconds: 2000), () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    "/profile",
                        (Route<dynamic> routes) => false,
                  );
                });
              },
            );
          }
        } else {
          // AwesomeDialog(
          //   context: context,
          //   dialogType: DialogType.error,
          //   title: "Anda tidak bisa melakukan absen!",
          //   desc: "Akun anda telah dinonaktifkan.",
          //   btnOkText: "Logout",
          //   btnOkOnPress: () {
          //     logout();
          //   },
          // )..show();
          QuickAlert.show(
            context: context,
            type: QuickAlertType.error, // Sama seperti DialogType.error
            title: "Anda tidak bisa melakukan absen!",
            text: "Akun anda telah dinonaktifkan.",
            confirmBtnText: "Logout",
            confirmBtnColor: Colors.red,
            animType: QuickAlertAnimType.slideInDown,
            barrierDismissible: false,
            onConfirmBtnTap: () {
              Navigator.of(context).pop(); // Tutup alert
              logout(); // Jalankan fungsi logout kamu
            },
          );
        }
      }
    } catch (_) {
      // ToastUtils.show('Request Time Out. Please try again!');
      Fluttertoast.showToast(
        msg: 'Request Time Out. Please try again!',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        // backgroundColor: Colors.red,
        // textColor: Colors.white,
        // fontSize: 16.0,
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    if (!mounted) {
      _connectivitySubscription.cancel();
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String version = About.version;

    return SmartRefresher(
      enablePullDown: true,
      enablePullUp: false,
      header: WaterDropMaterialHeader(
        backgroundColor: Colors.red,
      ),
      controller: _refreshController,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      child: BlocProvider(
        create: (BuildContext context) => ProfileBloc(),
        child: BlocListener<ProfileBloc, ProfileState>(
          bloc: _profileBloc,
          listener: (context, state) async {
            // print('listener status =>' + state.status.toString());
            switch (state.status) {
              case ProfileStatus.success:
              // Navigator.of(context, rootNavigator: true).pop(context);
                setKondisi(state);
                lokasiMasuk = 'Lat: ' + state.clockinlatitude + ' Long: ' + state.clockinlongitude;
                lokasiPulang = 'Lat: ' + state.clockoutlatitude + ' Long: ' + state.clockoutlongitude;

                print('SG: setKondisi 2 lokasiMasuk ${lokasiMasuk}');
                print('SG: setKondisi 2 lokasiPulang ${lokasiPulang}');

                // if(deleteToken == true){
                updateFcmToken(userID, firebaseAppToken, state);
                // }


                break;
              case ProfileStatus.failure:
              // Navigator.of(context, rootNavigator: true).pop(context);
              // print('listener failure ');
                Future.delayed(const Duration(microseconds: 2000), () {
                  Navigator.pushNamedAndRemoveUntil(context, "/no_connection",
                          (Route<dynamic> routes) => false);
                });
                break;
              default:
              // showProgressDialog(context);
                getPref();
            }
          },
          child: BlocBuilder<ProfileBloc, ProfileState>(
            bloc: _profileBloc,
            builder: (context, state) {
              switch (state.status) {
                case ProfileStatus.initial:
                  return Scaffold(
                    body: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Background image
                        Image.asset(
                          "assets/background/bg-potrait-3.jpg",
                          fit: BoxFit.cover,
                        ),

                        // Extend AppBar background
                        Positioned.fill(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              height: 100,
                              decoration: const BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(24),
                                  bottomRight: Radius.circular(24),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Content shimmer
                        Column(
                          children: [
                            // Custom AppBar shimmer
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 80, 16, 0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Shimmer.fromColors(
                                          baseColor: Colors.grey.shade400,
                                          highlightColor: Colors.grey.shade100,
                                          child: Container(
                                            height: 18,
                                            width: 120,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Shimmer.fromColors(
                                          baseColor: Colors.grey.shade400,
                                          highlightColor: Colors.grey.shade100,
                                          child: Container(
                                            height: 14,
                                            width: 80,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Shimmer.fromColors(
                                    baseColor: Colors.grey.shade400,
                                    highlightColor: Colors.grey.shade100,
                                    child: const CircleAvatar(
                                      radius: 28,
                                      backgroundColor: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Body shimmer
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Card tanggal & jam shimmer
                                  Card(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                        horizontal: 80,
                                      ),
                                      child: Column(
                                        children: [
                                          SizedBox(height: 50)

                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 40),

                                  // Tombol absen shimmer (bulat besar)
                                  Shimmer.fromColors(
                                    baseColor: Colors.grey.shade400,
                                    highlightColor: Colors.grey.shade100,
                                    child: Container(
                                      width: 140,
                                      height: 140,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 60),

                                  // Jam masuk & keluar shimmer
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 24),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: [
                                        _buildTimeShimmer(),
                                        _buildTimeShimmer(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Bottom nav shimmer
                    bottomNavigationBar: BottomNavigationBar(
                      backgroundColor: AppColors.background,
                      selectedItemColor: Colors.white,
                      unselectedItemColor: Colors.white70,
                      items: const [
                        BottomNavigationBarItem(
                          icon: Icon(Icons.public),
                          label: "HRIS",
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.logout),
                          label: "Logout",
                        ),
                      ],
                    ),
                  );
                default:
              }

              return Scaffold(

                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Background image
                    Image.asset(
                      "assets/background/bg-potrait-3.jpg",
                      fit: BoxFit.cover,
                    ),

                    // Lapisan AppBar background extend
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          height: 150, // atur tinggi agar sampai area tengah
                          decoration: const BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(24),
                              bottomRight: Radius.circular(24),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Content
                    Column(
                      children: [
                        // Custom AppBar
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 50, 16, 0),
                          decoration: const BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(24),
                              bottomRight: Radius.circular(24),
                            ),
                          ),
                          child: Row(
                            children: [
                              // Nama & jabatan dari state
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 10),
                                    Text(
                                      state.nama,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      state.jabatan,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Foto profil
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                child: ClipOval(
                                  child: (state.fotoProfil.isNotEmpty)
                                      ? Image.network(
                                    '${Endpoint.urlProfile}/${state.fotoProfil}',
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      // Jika URL error (misal 404)
                                      return const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.grey,
                                      );
                                    },
                                  )
                                      : const Icon(
                                    Icons.person,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Body rata tengah
                        Expanded(
                          child: localeReady
                              ? Column(
                            // mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Card(
                                color: Colors.white, // transparan biar nyatu ke bg
                                shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 4,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 80,
                                  ),
                                  child: Column(
                                    children: [
                                      // Hari, tanggal
                                      Text(
                                        _hariTanggal,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          color: AppColors.background,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      // const SizedBox(height: 2),


                                      // Jam real-time
                                      Text(
                                        _timeString,
                                        style: const TextStyle(
                                          fontSize: 48,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.background,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Tombol Absen Bulat
                              Container(
                              margin: const EdgeInsets.only(top: 0),
                              child:
                                Visibility(
                                  visible: _visibleButton, // kondisi lama tetap dipakai
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      checkStatus(userID); // fungsi lama tetap jalan
                                      // NotificationController.createNewNotification(context); // kalau mau dipakai lagi
                                    },
                                    style: ElevatedButton.styleFrom(
                                      shape: const CircleBorder(),
                                      padding: const EdgeInsets.all(40),
                                      backgroundColor: _colorButton,
                                      elevation: 1,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children:  [
                                        Icon(Icons.camera_alt_rounded,
                                            size: 60, color: Colors.white),
                                        SizedBox(height: 8),
                                        Text(
                                          _toolTip,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              Visibility(
                                visible: _visibleButton, // kondisi lama tetap dipakai
                                  child:
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children:  [
                                      Text(
                                        "Pastikan GPS & Kamera aktif untuk absen",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                ),
                              ),

                              Visibility(
                                visible: _visibleButtonMargin, // kondisi lama tetap dipakai
                                child:
                                SizedBox(height: 290),
                              ),

                              const SizedBox(height: 8),


                              // part jam masuk dan jam pulang
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // === Card Jam Masuk ===
                                    Expanded(
                                      child: Card(
                                        elevation: 4,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              // Foto profil
                                              ClipOval(
                                                child: (state.photoIn == '-' || state.photoIn.isEmpty)
                                                    ? Container(
                                                  width: 30,
                                                  height: 30,
                                                  decoration: const BoxDecoration(
                                                    color: Colors.white,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.person,
                                                    size: 20,
                                                    color: Colors.grey,
                                                  ),
                                                )
                                                    : Image.network(
                                                  "${Endpoint.urlFoto}/${state.photoIn}",
                                                  width: 30,
                                                  height: 30,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    // Kalau gagal load gambar
                                                    return Container(
                                                      width: 30,
                                                      height: 30,
                                                      decoration: const BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.person,
                                                        size: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),

                                              const SizedBox(width: 8),

                                              // Teks
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    "Jam Masuk",
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    clockin.toString() + ' ' + state.dateIn,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors.backgroundSecond,
                                                    ),
                                                  ),
                                                  // const SizedBox(height: 4),
                                                  // Text(
                                                  //   state.dateIn,
                                                  //   style: const TextStyle(
                                                  //     fontSize: 12,
                                                  //     color: AppColors.backgroundSecond,
                                                  //   ),
                                                  // ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    // === Card Jam Keluar ===
                                    Expanded(
                                      child: Card(
                                        elevation: 4,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              // Foto profil
                                              ClipOval(
                                                child: (state.photoOut == '-' || state.photoOut.isEmpty)
                                                    ? Container(
                                                  width: 30,
                                                  height: 30,
                                                  decoration: const BoxDecoration(
                                                    color: Colors.white,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.person,
                                                    size: 20,
                                                    color: Colors.grey,
                                                  ),
                                                )
                                                    : Image.network(
                                                  "${Endpoint.urlFoto}/${state.photoOut}",
                                                  width: 30,
                                                  height: 30,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return Container(
                                                      width: 30,
                                                      height: 30,
                                                      decoration: const BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.person,
                                                        size: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),

                                              const SizedBox(width: 8),

                                              // Teks
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    "Jam Keluar",
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    state.clockOut + " " + state.dateOut,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors.backgroundSecond,
                                                    ),
                                                  ),
                                                  // const SizedBox(height: 4),
                                                  // Text(
                                                  //   state.dateOut,
                                                  //   style: const TextStyle(
                                                  //     fontSize: 12,
                                                  //     color: AppColors.backgroundSecond,
                                                  //   ),
                                                  // ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                              ),

                              // part lokasi masuk
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Card(
                                        elevation: 4,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              // Foto profil
                                              ClipOval(
                                                child: Container(
                                                  width: 40,
                                                  height: 40,
                                                  decoration: const BoxDecoration(
                                                    color: Colors.greenAccent,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.pin_drop_outlined,
                                                    size: 30,
                                                    color: Colors.white,
                                                  ),
                                                )
                                              ),
                                              const SizedBox(width: 8),

                                              // Teks
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    "Lokasi Perangkat Masuk",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    lokasiMasuk,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors.backgroundSecond,
                                                    ),
                                                  ),

                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                              ),
                              // part lokasi pulang
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Card(
                                        elevation: 4,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              // Foto profil
                                              ClipOval(
                                                  child: Container(
                                                    width: 40,
                                                    height: 40,
                                                    decoration: const BoxDecoration(
                                                      color: Colors.greenAccent,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons.pin_drop_outlined,
                                                      size: 30,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                              ),
                                              const SizedBox(width: 8),

                                              // Teks
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    "Lokasi Perangkat Pulang",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    lokasiPulang,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors.backgroundSecond,
                                                    ),
                                                  ),

                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                              ),

                            ],
                          )
                              : const Center(
                            child: CircularProgressIndicator(color: Colors.orange),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                bottomNavigationBar: BottomNavigationBar(
                  backgroundColor: AppColors.background,
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white70,
                  currentIndex: _selectedIndex,
                  onTap: _onNavTap,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.public),
                      label: "HRIS",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.logout),
                      label: "Logout",
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTimeShimmer() {
    return Column(
      children: [
        Shimmer.fromColors(
          baseColor: Colors.grey.shade400,
          highlightColor: Colors.grey.shade100,
          child: const CircleAvatar(
            radius: 25,
            backgroundColor: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Shimmer.fromColors(
          baseColor: Colors.grey.shade400,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 16,
            width: 80,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Shimmer.fromColors(
          baseColor: Colors.grey.shade400,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 14,
            width: 60,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

}