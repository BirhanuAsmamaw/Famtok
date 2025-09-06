import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart' as xml;


class MorApiServices {
  // Read server IP and secret key from .env
  final String? serverIp = dotenv.env['MOR_SERVER_IP'];
  final String? apiSecretKey = dotenv.env['MOR_API_SECRET_KEY'];
  final String? uniqueHash = dotenv.env['MOR_UNIQUE_HASH'];


  /// Returns `true` if the registration is successful, otherwise `false`.
  Future<bool> signup({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String phone,
    required String countryId,
    required String password1,
    required String password2,
  }) async {
    // Ensure that environment variables are loaded
    if (serverIp == null || apiSecretKey == null || uniqueHash == null) {
      throw Exception("MOR_SERVER_IP, MOR_API_SECRET_KEY, or MOR_UNIQUE_HASH is not set in the .env file.");
    }

    // Define the device type
    const String deviceType = 'SIP';

    // Parameters to be included in the hash, in the specified order
    final paramsForHash = {
      'email': email,
      'id': uniqueHash!,
      'device_type': deviceType,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
    };

    // Construct the string to hash
    final hashInput = paramsForHash.values.join('') + apiSecretKey!;
    final hash = sha1.convert(utf8.encode(hashInput)).toString();

    // Parameters for the POST request
    final postParams = {
      ...paramsForHash,
      'password': password1,
      'password2': password2,
      'country_id': countryId,
      'phone': phone,
      'hash': hash,
    };

    // Build the API URL
    final url = Uri.parse("http://$serverIp/billing/api/user_register");

    // Send the HTTP POST request
    final response = await http.post(url, body: postParams);

    // Check if the registration was successful
    if (response.statusCode == 200) {
      // Parse the XML response to check for success
      final responseBody = response.body;
      if (responseBody.contains('<success>Registration successful</success>')) {
        return true;
      }
    }

    return false;
  }

  

  /// Returns the HTTP response from the login API call.
  Future<http.Response> login({
    required String username,
    required String password,
  }) async {
    // Ensure that environment variables are loaded
    if (serverIp == null || apiSecretKey == null) {
      throw Exception("MOR_SERVER_IP or MOR_API_SECRET_KEY is not set in the .env file.");
    }

    // The additional parameter is the password. Adjust this if the API requires more.
    final additionalParams = "p=$password";

    // Construct the hash using SHA1 as required by the MOR API.
    final hashInput = "$username$apiSecretKey$additionalParams";
    final hash = sha1.convert(utf8.encode(hashInput)).toString();

    // Build the API URL; note that "user_login" is the MOR API endpoint for login.
    final url = Uri.parse("http://$serverIp/billing/api/user_login?u=$username&p=$password&hash=$hash");

    // Send the HTTP POST request
    final response = await http.post(url);

    return response;
  }




/// Returns `true` if the payment is successful, otherwise `false`.
Future<bool> createPayment({
  required String userId,
  required String pCurrency,
  required String paymentType,
  required double amount,
  String? transaction,
  String? payerEmail,
  String? commentsForUser,
}) async {
  // Ensure that environment variables are loaded
  if (serverIp == null || apiSecretKey == null || uniqueHash == null) {
    throw Exception("MOR_SERVER_IP, MOR_API_SECRET_KEY, or MOR_UNIQUE_HASH is not set in the .env file.");
  }

  // Construct the parameters for the hash
  final paramsForHash = {
    'user_id': userId,
    'p_currency': pCurrency,
    'paymenttype': paymentType,
    'amount': amount.toString(),
    'transaction': transaction ?? '',
    'payer_email': payerEmail ?? '',
    'comments_for_user': commentsForUser ?? '',
    'u': uniqueHash!, // Assuming the unique hash is used as the username for authentication
  };

  // Construct the string to hash
  final hashInput = paramsForHash.values.join('') + apiSecretKey!;
  final hash = sha1.convert(utf8.encode(hashInput)).toString();

  // Parameters for the POST request
  final postParams = {
    ...paramsForHash,
    'hash': hash,
  };

  // Build the API URL for creating the payment
  final url = Uri.parse("http://$serverIp/billing/api/payment_create");

  // Send the HTTP POST request
  final response = await http.post(url, body: postParams);

  // Check if the payment creation was successful
  if (response.statusCode == 200) {
    // Parse the XML response to check for success
    final responseBody = response.body;
    if (responseBody.contains('<status>ok</status>')) {
      return true;
    }
  }

  return false;
}


/// Retrieves a list of payments for a specified user.
///
/// Returns a list of payments or throws an error if the request fails.
Future<List<Map<String, dynamic>>> getPayments({
  required String username,
  required String sUserId,
  String? sFrom,
  String? sTill,
  String? sTransaction,
  String? sCompleted,
  String? sPaymentType,
  double? sAmountMin,
  double? sAmountMax,
  String? sCurrency,
}) async {
  // Ensure that environment variables are loaded
  if (serverIp == null || apiSecretKey == null || uniqueHash == null) {
    throw Exception("MOR_SERVER_IP, MOR_API_SECRET_KEY, or MOR_UNIQUE_HASH is not set in the .env file.");
  }

  // Construct the parameters for the hash
  final paramsForHash = {
    's_user_id': sUserId,
    's_from': sFrom ?? '',
    's_till': sTill ?? '',
    's_transaction': sTransaction ?? '',
    's_completed': sCompleted ?? '',
    's_paymenttype': sPaymentType ?? '',
    's_amount_min': sAmountMin?.toString() ?? '',
    's_amount_max': sAmountMax?.toString() ?? '',
    's_currency': sCurrency ?? '',
    'u': uniqueHash!,
  };

  // Construct the string to hash (username is not included in hash)
  final hashInput = paramsForHash.values.join('') + apiSecretKey!;
  final hash = sha1.convert(utf8.encode(hashInput)).toString();

  //Parameters for the POST request
  final postParams = {
    'u': username,
    's_user_id': sUserId,
    'hash': hash,
    's_from': sFrom ?? '',
    's_till': sTill ?? '',
    's_transaction': sTransaction ?? '',
    's_completed': sCompleted ?? '',
    's_paymenttype': sPaymentType ?? '',
    's_amount_min': sAmountMin?.toString() ?? '',
    's_amount_max': sAmountMax?.toString() ?? '',
    's_currency': sCurrency ?? '',
  };

  // Build the API URL for getting payments
  final url = Uri.parse("http://$serverIp/billing/api/payments_get");

  // Send the HTTP POST request
  final response = await http.post(url, body: postParams);

  // Check if the request was successful
  if (response.statusCode == 200) {
    // Parse the XML response
    final responseBody = response.body;
    return _parsePaymentsResponse(responseBody);
  } else {
    throw Exception('Failed to retrieve payments: ${response.body}');
  }
}

/// Parses the XML response and returns a list of payments.
List<Map<String, dynamic>> _parsePaymentsResponse(String responseBody) {
  final xmlDocument = xml.XmlDocument.parse(responseBody);
  final paymentsList = <Map<String, dynamic>>[];

  final payments = xmlDocument.findAllElements('payment');
  for (final payment in payments) {
    paymentsList.add({
      'user': payment.findElements('user').single.text,
      'payer': payment.findElements('payer').single.text,
      'transaction_id': payment.findElements('transaction_id').single.text,
      'date': payment.findElements('date').single.text,
      'confirm_date': payment.findElements('confirm_date').single.text,
      'type': payment.findElements('type').single.text,
      'amount': double.tryParse(payment.findElements('amount').single.text) ?? 0.0,
      'fee': double.tryParse(payment.findElements('fee').single.text) ?? 0.0,
      'amount_with_tax': double.tryParse(payment.findElements('amount_with_tax').single.text) ?? 0.0,
      'currency': payment.findElements('currency').single.text,
      'completed': payment.findElements('completed').single.text == '1',
      'confirmed_by_admin': payment.findElements('confirmed_by_admin').single.text == '1',
      'comments_for_user': payment.findElements('comments_for_user').single.text,
      'user_balance_before_payment': double.tryParse(payment.findElements('user_balance_before_payment').single.text) ?? 0.0,
      'user_balance_after_payment': double.tryParse(payment.findElements('user_balance_after_payment').single.text) ?? 0.0,
    });
  }

  return paymentsList;
}


}
