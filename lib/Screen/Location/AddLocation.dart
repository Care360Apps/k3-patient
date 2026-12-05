import 'dart:async';
import 'package:doctro_patient/Screen/Location/Showlocation.dart';
import 'package:doctro_patient/Screen/Location/care360_place_search.dart';
import 'package:doctro_patient/api/retrofit_Api.dart';
import 'package:doctro_patient/api/network_api.dart';
import 'package:doctro_patient/const/prefConstatnt.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:doctro_patient/Chat/loading_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:doctro_patient/nearby/maplibre_marker_adapter.dart';
import 'package:doctro_patient/nearby/maplibre_nearby_map.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show LatLng;
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import '../../api/base_model.dart';
import '../../api/server_error.dart';
import '../../const/Palette.dart';
import '../../const/app_string.dart';
import '../../const/preference.dart';
import '../../localization/localization_constant.dart';
import '../../model/common_response.dart';

class AddLocation extends StatefulWidget {
  final bool returnToPicker;
  final double? currentLat;
  final double? currentLong;

  AddLocation({
    this.returnToPicker = false,
    this.currentLat,
    this.currentLong,
  });

  @override
  _AddLocationState createState() => _AddLocationState();
}

class _AddLocationState extends State<AddLocation> {
  bool loading = false;


  String address = "";
  double selectLat = 0.0;
  double selectLang = 0.0;

  bool _locating = false;
  bool _hasSelection = false;
  int _selectionRevision = 0;

  LatLng? _initialCameraPosition;
  double _mapZoom = 13;

  TextEditingController _textFullAddress = new TextEditingController();
  TextEditingController _textAddressLabel = new TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied, we cannot request permissions.');
    }
    return await Geolocator.getCurrentPosition();
  }

  @override
  void initState() {
    super.initState();
    final initialLat = widget.currentLat ?? 9.082;
    final initialLong = widget.currentLong ?? 8.6753;
    _initialCameraPosition = validMapCoordinates(initialLat, initialLong)
        ? LatLng(initialLat, initialLong) : const LatLng(9.082, 8.6753);
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    final revision = _selectionRevision;
    try {
      final position = await _determinePosition().timeout(
        const Duration(seconds: 15),
      );
      if (!mounted || revision != _selectionRevision) return;
      final point = LatLng(position.latitude, position.longitude);
      _selectPointOnMap(point);
    } catch (_) {
      if (!mounted || revision != _selectionRevision) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Current location is unavailable. Search for an address or select a point on the map.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  void dispose() {
    _textFullAddress.dispose();
    _textAddressLabel.dispose();
    super.dispose();
  }

  /// Selecting a map point must work even when legacy Places search has
  /// no separate web-service key. Do not invent a formatted street address:
  /// the patient enters the address and label before confirming.
  void _selectPointOnMap(LatLng point) {
    if (!mounted || !validMapCoordinates(point.latitude, point.longitude)) return;
    setState(() {
      _selectionRevision++;
      _hasSelection = true;
      _textFullAddress.clear();
      selectLat = point.latitude;
      selectLang = point.longitude;
      _initialCameraPosition = point;
      address = '';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Location selected. Enter the address and label below to save.',
        ),
        duration: Duration(seconds: 4),
      ),
    );
  }

  Future<bool> onWillPop() {
    if (widget.returnToPicker) return Future.value(!loading);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ShowLocation(),
      ),
    );
    return Future.value(true);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop,
      child: SafeArea(
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: ModalProgressHUD(
            inAsyncCall: loading,
            opacity: 0.5,
            progressIndicator: SpinKitFadingCircle(
              color: Palette.blue,
              size: 50.0,
            ),
            child: Column(
              children: [
                Expanded(
                  flex: 5,
                  child: Stack(
                    children: [
                      MapLibreNearbyMap(
                        latitude: _initialCameraPosition!.latitude,
                        longitude: _initialCameraPosition!.longitude,
                        zoom: _mapZoom,
                        showRecenter: false,
                        onMapTap: _selectPointOnMap,
                        pins: [
                          if (_hasSelection) NearbyMapPin(
                            id: 'selection',
                            latitude: _initialCameraPosition!.latitude,
                            longitude: _initialCameraPosition!.longitude,
                            title: 'Selected location',
                          ),
                        ],
                      ),
                      Positioned(
                        right: 12,
                        top: 12,
                        child: FloatingActionButton.small(
                          heroTag: null,
                          tooltip: 'Use current location',
                          onPressed: _locating ? null : _useCurrentLocation,
                          child: _locating
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.my_location),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        child: GestureDetector(
                          onTap: () {
                            if (widget.returnToPicker) { if (!loading) Navigator.pop(context, false); return; }
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ShowLocation(),
                              ),
                            );
                          },
                          child: Icon(
                            Icons.arrow_back_ios,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Scaffold(
                    resizeToAvoidBottomInset: false,
                    body: GestureDetector(
                      onTap: () {
                        FocusScope.of(context).unfocus();
                      },
                      child: Form(
                        key: formKey,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final place = await showCare360PlaceSearch(context);
                                    if (!mounted || place == null) return;
                                    setState(() {
                                      _selectionRevision++;
                                      _hasSelection = true;
                                      address = place.address;
                                      _textFullAddress.text = place.address;
                                      selectLat = place.latitude;
                                      selectLang = place.longitude;
                                      _initialCameraPosition =
                                          LatLng(place.latitude, place.longitude);
                                      _mapZoom = 17;
                                    });
                                  },
                                  child: Container(
                                    alignment: AlignmentDirectional.centerStart,
                                    height: 40,
                                    decoration: BoxDecoration(color: Palette.dark_white, borderRadius: BorderRadius.circular(10)),
                                    child: RichText(
                                      text: TextSpan(
                                        children: [
                                          WidgetSpan(
                                            child: Padding(
                                              padding: EdgeInsets.only(right: 10, left: 10),
                                              child: SvgPicture.asset(
                                                'assets/icons/Map_Search.svg',
                                                width: 15,
                                                height: 15,
                                              ),
                                            ),
                                          ),
                                          address == "null" || address == ""
                                              ? TextSpan(
                                                  text: getTranslated(context, AppString.addLocation_searchLocation).toString(),
                                                  // 'Search Location',
                                                  style: TextStyle(color: Palette.blue, fontWeight: FontWeight.bold, fontSize: 14),
                                                )
                                              : TextSpan(
                                                  text: '$address',
                                                  style: TextStyle(color: Palette.dark_grey, fontWeight: FontWeight.bold, fontSize: 16),
                                                )
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 15),
                                  child: Text(
                                    getTranslated(context, AppString.addLocation_attachLabel).toString(),
                                    // 'Attach Label',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Card(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                    child: Container(
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 10, right: 10, top: 2, bottom: 2),
                                        child: TextFormField(
                                          controller: _textAddressLabel,
                                          textCapitalization: TextCapitalization.words,
                                          // Preserve Nigerian place names and spaces, including
                                          // Yoruba/Igbo diacritics. Validate on submit instead.
                                          decoration: InputDecoration(
                                            contentPadding: EdgeInsets.only(left: 10),
                                            hintText: getTranslated(context, AppString.addLocation_attachLabel_hint).toString(),
                                            hintStyle: TextStyle(
                                              fontSize: 16,
                                              color: Palette.dark_grey,
                                            ),
                                            border: OutlineInputBorder(
                                              borderSide: BorderSide.none,
                                            ),
                                            filled: true,
                                            fillColor: Palette.white,
                                          ),
                                          validator: (String? value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return getTranslated(context, AppString.addLocation_attachLabel_validator).toString();
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 20),
                                  child: Text(
                                    getTranslated(context, AppString.addLocation_address).toString(),
                                    // 'House No./Flat No./Floor/Building',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Container(
                                    height: 100,
                                    child: Card(
                                      elevation: 3,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10.0),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: TextFormField(
                                          controller: _textFullAddress,
                                          keyboardType: TextInputType.text,
                                          // Allow multiword, Unicode and numbered street addresses.
                                          decoration: InputDecoration(contentPadding: EdgeInsets.only(left: 10), hintText: getTranslated(context, AppString.addLocation_address_hint).toString(), border: InputBorder.none),
                                          maxLines: 3,
                                          style: TextStyle(fontSize: 16, color: Palette.dark_grey),
                                          validator: (String? value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return getTranslated(context, AppString.addLocation_address_validator).toString();
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 20),
                                  child: Container(
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        if (formKey.currentState!.validate()) {
                                          if (_hasSelection && validMapCoordinates(selectLat, selectLang)) {
                                            callApiAddAddress();
                                          } else {
                                            Fluttertoast.showToast(
                                              msg: "Please Search Address & Select",
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                              backgroundColor: Palette.blue,
                                              textColor: Palette.white,
                                            );
                                          }
                                        }
                                      },
                                      style: ButtonStyle(
                                        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                                          RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15.0),
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        getTranslated(context, AppString.addLocation_addAddress_button).toString(),
                                        // 'Add Address'
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<BaseModel<CommonResponse>> callApiAddAddress() async {
    CommonResponse response;
    if (!mounted || loading || !_hasSelection || !validMapCoordinates(selectLat, selectLang)) return BaseModel();
    if (!_hasAuthToken()) {
      Fluttertoast.showToast(
        msg: "Please login again",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      if (widget.returnToPicker) { Navigator.pop(context, false); } else { Navigator.pushReplacementNamed(context, "SignIn"); }
      return BaseModel();
    }
    Map<String, dynamic> body = {
      "address": _textFullAddress.text.trim(),
      "label": _textAddressLabel.text.trim(),
      "lat": '$selectLat',
      "lang": '$selectLang',
    };
    setState(() => loading = true);
    try {
      response = await RestClient(RetroApi().dioData()).addAddressRequest(body).timeout(const Duration(seconds: 20));
      if (!mounted) return BaseModel()..data = response;
      if (response.success == true) {
        setState(
          () {
            Fluttertoast.showToast(
              msg: getTranslated(context, AppString.addLocation_successFullyAddAddress_toast).toString(),
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              backgroundColor: Palette.blue,
              textColor: Palette.white,
            );
            if (widget.returnToPicker) { Navigator.pop(context, true); } else { Navigator.pushReplacementNamed(context, "ShowLocation"); }
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Address was not saved. Review your details and retry.')));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Address save could not be confirmed. Check saved addresses before retrying.')));
      return BaseModel()..setException(ServerError.withError(error: error));
    } finally {
      if (mounted) setState(() => loading = false);
    }
    return BaseModel()..data = response;
  }

  bool _hasAuthToken() {
    return SharedPreferenceHelper.getBoolean(Preferences.has_auth_token);
  }
}
