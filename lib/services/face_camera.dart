import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';

import 'package:face_camera/face_camera.dart';
import 'package:get/get.dart';
import 'package:attendance/bloc/profile/profile_bloc.dart';
import 'package:attendance/config/endpoint.dart';
import 'package:http/http.dart' as http;
import 'package:attendance/controller/ProfileController.dart';
import 'package:attendance/ui/navigation_screen.dart';
// import 'package:login_absen/core/controller/ProfileController.dart';
import 'package:geolocator/geolocator.dart';
import 'package:quickalert/quickalert.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FaceCamera.initialize();
  runApp(const FaceCameraWidget(
    statusCheckin: '',
    userId: '',
    idShift: '',
    shift: '',
  ));
}

class FaceCameraWidget extends StatefulWidget {
  final String statusCheckin;
  final String userId;
  final String idShift;
  final String shift;
  const FaceCameraWidget(
      {Key? key,
        required this.statusCheckin,
        required this.userId,
        required this.idShift,
        required this.shift})
      : super(key: key);

  @override
  State<FaceCameraWidget> createState() => _FaceCameraWidgetState();
}

class _FaceCameraWidgetState extends State<FaceCameraWidget> {
  File? _capturedImage;
  final ProfileBloc profileBloc = ProfileBloc();
  late FaceCameraController controller;
  bool _faceDetected = false; // state untuk wajah terdeteksi
  bool _isLoading = false; // state untuk loading

  @override
  void initState() {
    // if (Platform.isAndroid) WebView.platform = AndroidWebView();


    controller = FaceCameraController(
      autoCapture: false,
      defaultCameraLens: CameraLens.front,
      imageResolution: ImageResolution.ultraHigh,

      onCapture: (File? image) {
        if (this.mounted) {
          setState(() => _capturedImage = image);
        }
      },
      onFaceDetected: (Face? face) {
        print('SG: FaceCamera onFaceDetected');

        if (face != null) {
          setState(() {
            // Contoh: bisa menambahkan indikator wajah terdeteksi
            _faceDetected = true;
          });
          print('SG: FaceCamera detected: ${face.boundingBox}');
        } else {
          setState(() {
            _faceDetected = false;
            print('SG: FaceCamera not detected');

          });
        }
      },
    );
    super.initState();
  }


  @override
  void dispose() {
    super.dispose();
  }

  Future<Position?> _getCurrentPosition(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // 🔹 Timeout untuk menghindari hang total
      serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 3), onTimeout: () => false);

      if (!serviceEnabled) {
        Future.microtask(() {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.warning,
            animType: AnimType.bottomSlide,
            title: 'GPS Tidak Aktif',
            desc: 'Silakan aktifkan lokasi (GPS) terlebih dahulu.',
            btnOkText: 'Buka Pengaturan',
            btnOkOnPress: () {
              Geolocator.openLocationSettings();
            },
          ).show();
        });
        // ✅ langsung return null (tidak menunggu user menutup dialog)
        return null;
      }

      // 🔹 Cek izin lokasi
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        Future.microtask(() {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.warning,
            animType: AnimType.bottomSlide,
            title: 'Izin Lokasi Diperlukan',
            desc: 'Aplikasi memerlukan izin lokasi untuk absen.\nSilakan aktifkan di pengaturan.',
            btnOkText: 'Buka Pengaturan',
            btnOkOnPress: () {
              Geolocator.openAppSettings();
            },
          ).show();
        });
        return null;
      }

      // 🔹 Ambil posisi (dengan timeout supaya tidak menggantung)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 5), onTimeout: () {
        Future.microtask(() {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.bottomSlide,
            title: 'Gagal Mengambil Lokasi',
            desc: 'Pastikan GPS aktif dan sinyal GPS kuat.',
            btnOkOnPress: () {},
          ).show();
        });
        return Future.value(null);
      });

      return position;
    } catch (e) {
      Future.microtask(() {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.bottomSlide,
          title: 'Kesalahan Lokasi',
          desc: e.toString(),
          btnOkOnPress: () {},
        ).show();
      });
      return null;
    }
  }



  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        disabledColor: Colors.white24,
      ),
      home: Scaffold(
        // appBar: AppBar(
        //   title: const Text('FaceCamera example app'),
        // ),
          body: Builder(builder: (context) {
            if (_capturedImage != null) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        flex: 2,
                        child: Transform.flip(
                          flipX: true,
                          child: Image.file(
                            _capturedImage!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Container(
                        width: double.infinity,
                        height: 80.0,
                        // color: Colors.red[700],
                        child: Center(
                          child: _isLoading
                              ? CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : IconButton(
                            icon: CircleAvatar(
                              radius: 35,
                              foregroundColor: null,
                              child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Icon(Icons.check, size: 32),
                              ),
                            ),
                            onPressed: () async {
                              if (this.mounted) {
                                if (_capturedImage != null) {
                                  profileBloc.add(InitialProfile());

                                  setState(() => _isLoading = true);
                                  // 🔹 Ambil lokasi dulu
                                  Position? position = await _getCurrentPosition(context);
                                  if (position == null) {
                                    // 👉 Lokasi gagal didapat → tampilkan peringatan, tapi jangan macet
                                    setState(() => _isLoading = false);
                                    return;
                                  }
                                  double latitude = position.latitude;
                                  double longitude = position.longitude;



                                  print("Lokasi terkini: lat=$latitude, long=$longitude");

                                  if (widget.statusCheckin == 'checkin') {
                                    setState(() => _isLoading = true); // mulai loading

                                    var result = await ProfileController().prosesCheckin(
                                        usrId: widget.userId,
                                        clockIn: '${DateTime.now()}',
                                        imageFile: _capturedImage!,
                                        idShift: widget.idShift,
                                        shift: widget.shift,
                                        latitude: latitude.toString(),
                                        longitude: longitude.toString(),
                                    );

                                    // if (this.mounted) {
                                    //   setState(() => _capturedImage = null);
                                    // }


                                    // Get.offAll(NavigationScreen());
                                    print("SG: facecamera proses checkin ${result.toString()}");

                                    if (result == 200 || result == 201) {
                                      showSuccessDialog(context, 'checkin',
                                          result);
                                    } else {
                                      showErrorDialog(context, 'checkin',
                                          result);
                                    }
                                  } else {
                                    setState(() => _isLoading = true); // mulai loading

                                    print("Lokasi terkini prosesCheckout: lat=$latitude, long=$longitude");

                                    var result = await ProfileController()
                                        .prosesCheckout(
                                        usrId: widget.userId,
                                        clockOut: '${DateTime.now()}',
                                        imageFile: _capturedImage!,
                                        idShift: widget.idShift,
                                        shift: widget.shift,
                                        latitude: latitude.toString(),
                                        longitude: longitude.toString());


                                    print("SG: facecamer proses checkout ${result}");
                                    if (result == 200) {
                                      showSuccessDialog(context, 'checkout',
                                          result);
                                    } else {
                                      showErrorDialog(context, 'checkout',
                                          result);
                                    }
                                  }
                                } else {
                                  setState(() => _isLoading = false); // mulai loading

                                }
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 25,
                    bottom: 20,
                    child: IconButton(
                      icon: Icon(Icons.person, size: 32),
                      onPressed: () {
                        if (this.mounted) {
                          // jika ingin mengulangi camera
                          setState(() => _capturedImage = null);
                        }
                      },
                    ),
                  ),
                ],
              );
            }
            return SmartFaceCamera(
              controller: controller,
              showCaptureControl: true,
              showCameraLensControl: false,
              showFlashControl: false,
              autoDisableCaptureControl: false,
              // autoDisableCaptureControl: !_faceDetected, // tombol hanya aktif saat faceDetected

            );
          })),
    );
  }

  // Future<dynamic> prosesCheckin(
  //     {required String usrId,
  //       required String clockIn,
  //       required File imageFile,
  //       required String idShift,
  //       required String shift,
  //       required String latitude,
  //       required String longitude,
  //
  //       profileBloc,
  //       apiToken}) async {
  //   print("SG: cekin call");
  //   print("SG: cekin usrId ${usrId}");
  //   print("SG: cekin latitude ${latitude}");
  //   print("SG: cekin longitude ${longitude}");
  //
  //
  //   var uri = Uri.parse(Endpoint.checkin);
  //   // print('Endpoint.checkin => ' + Endpoint.checkin);
  //   var request = new http.MultipartRequest("POST", uri);
  //   var multiPartFile = new http.MultipartFile.fromBytes(
  //     "foto",
  //     imageFile.readAsBytesSync(),
  //     filename: imageFile.path,
  //   );
  //
  //   request.files.add(multiPartFile);
  //   request.fields['employee_id'] = usrId;
  //   request.fields['clock_in'] = clockIn;
  //   request.fields['id_shift'] = idShift;
  //   request.fields['shift'] = shift;
  //   request.fields['latitude'] = latitude;
  //   request.fields['longitude'] = longitude;
  //
  //   print("SG: cekin latitude ${latitude}");
  //   print("SG: cekin longitude ${longitude}");
  //
  //   var response = await request.send();
  //
  //   return response.statusCode;
  // }

  // Future<dynamic> prosesCheckout(
  //     {required String usrId,
  //       required String clockOut,
  //       required File imageFile,
  //       required String idShift,
  //       required String shift,
  //       required String latitude,
  //       required String longitude,
  //       profileBloc,
  //       apiToken}) async {
  //   var uri = Uri.parse(Endpoint.checkout);
  //   var request = new http.MultipartRequest("POST", uri);
  //
  //   var multiPartFile = new http.MultipartFile.fromBytes(
  //     "foto",
  //     imageFile.readAsBytesSync(),
  //     filename: imageFile.path,
  //   );
  //
  //   request.files.add(multiPartFile);
  //   request.fields['employee_id'] = usrId;
  //   request.fields['clock_out'] = clockOut;
  //   request.fields['id_shift'] = idShift;
  //   request.fields['shift'] = shift;
  //   request.fields['latitude'] = latitude;
  //   request.fields['longitude'] = longitude;
  //
  //   var response = await request.send();
  //   return response.statusCode;
  //   // return 200;
  // }

  void showSuccessDialog(
      BuildContext context, String message, result) {
    String title = "";
    if (message == 'checkin') {
      title = "Check In Success";
    } else {
      title = "Check Out Success";
    }
    message = "";

    // AwesomeDialog(
    //   context: context,
    //   dialogType: DialogType.success, // Menentukan tipe dialog sukses
    //   animType: AnimType.topSlide, // Animasi muncul dari atas
    //   title: title, // Judul dialog
    //   desc: message, // Deskripsi tambahan
    //   btnOkOnPress: () {
    //     print("Tombol OK ditekan");
    //     if (this.mounted) {
    //       setState(() => _capturedImage = null);
    //     }
    //     Get.offAll(NavigationScreen());
    //   },
    //   btnOkText: "OK", // Tombol OK
    //   btnOkColor: Colors.green, // Warna tombol OK
    //   dismissOnTouchOutside: true,
    //       onDismissCallback: (tpe) {
    //     Get.offAll(NavigationScreen());
    //   },
    // ).show();
    QuickAlert.show(
      context: context,
      type: QuickAlertType.success,        // Sama dengan DialogType.success
      title: title,                        // Judul
      text: message,                       // Deskripsi
      confirmBtnText: "OK",                // Tombol OK
      confirmBtnColor: Colors.green,       // Warna tombol OK
      barrierDismissible: true,            // Bisa ditutup dengan tap di luar
      animType: QuickAlertAnimType.slideInDown, // Mirip animasi topSlide
      onConfirmBtnTap: () {
        print("Tombol OK ditekan");
        // Pastikan context masih aktif
        if (context.mounted) {
          // Kalau kamu di StatefulWidget, gunakan setState di sana
          // Misal lewat callback atau variable global
          // Contoh: setState(() => _capturedImage = null);
        }
        Get.offAll(NavigationScreen());
        Navigator.of(context).pop(); // Tutup alert
      },
      onCancelBtnTap: () {
        Get.offAll(NavigationScreen());
        Navigator.of(context).pop(); // Tutup alert juga
      },
    );
  }

  void showErrorDialog(
      BuildContext context, String message, result) {
    String title = "";
    if (message == 'checkin') {
      title = "Check In Failed";
    } else {
      title = "Check Out Failed";
    }
    message = "result : ${result} ";

    // AwesomeDialog(
    //   context: context,
    //   dialogType: DialogType.error, // Menentukan tipe dialog sukses
    //   animType: AnimType.topSlide, // Animasi muncul dari atas
    //   title: title, // Judul dialog
    //   desc: message, // Deskripsi tambahan
    //   btnOkOnPress: () {
    //     print("Success Dialog Closed");
    //   },
    //   btnOkText: "OK", // Tombol OK
    //   btnOkColor: Colors.red, // Warna tombol OK
    // ).show();
    QuickAlert.show(
      context: context,
      type: QuickAlertType.error,           // Sama seperti DialogType.error
      title: title,                         // Judul dialog
      text: message,                        // Deskripsi pesan
      confirmBtnText: "OK",                 // Teks tombol
      confirmBtnColor: Colors.red,          // Warna tombol OK
      barrierDismissible: false,            // Supaya tidak tertutup tanpa ditekan OK
      animType: QuickAlertAnimType.slideInDown, // Animasi mirip topSlide
      onConfirmBtnTap: () {
        print("Success Dialog Closed");
        Navigator.of(context).pop(); // Tutup dialog setelah ditekan OK
      },
    );  }
}