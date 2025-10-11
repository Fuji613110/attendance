import 'package:shared_preferences/shared_preferences.dart';

class Endpoint {
  late String ip;

  // static String _baseIP = "https://trusmiverse.com"; //public
  static String _baseIP = "https://absensi.siproper.cloud"; //public
  // static String _baseIP = "http://192.168.10.125"; //public



  //
  // static String _baseIP = "https://api_login.nelvinshopp.my.id";
  // static String _baseIP = "https://dev4.siproper.cloud";

  // static String _baseURL = "$_baseIP/absensi2/api";
  static String _baseURL = "$_baseIP/api";

  static String login = "$_baseURL/login";
  static String checkin = "$_baseURL/check_in";
  static String checkout = "$_baseURL/check_out";
  static String profil = "$_baseURL/profil";
  static String cekCon = "$_baseURL/cek_con";
  static String baseUrl = "$_baseURL";
  static String baseIp = "$_baseIP";
  static String urlFoto = "$_baseIP/assets/hr_upload";
  static String urlGif = "$_baseIP/img";
  static String urlLottie = "$_baseIP/absensi2/assets/lottie/";
  static String urlProfile = "$_baseIP/hr/uploads/profile";
  static String breakout = "$_baseURL/break_out";
  static String breakin = "$_baseURL/break_in";
  static String hrSystem = "$_baseIP/hr/bypass/login2";
  static String insertQuiz = "$_baseURL/insert_quiz";
  static String insertQuizTemp = "$_baseURL/insert_quiz_temp";

  getIP() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    ip = pref.getString('IpAddress')!;
  }
}