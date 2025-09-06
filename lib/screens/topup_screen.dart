import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:famtok/app_theme.dart';
import 'package:famtok/db/database_helper.dart';

class TopupScreen extends StatefulWidget {
  const TopupScreen({super.key});

  @override
  _TopupScreenState createState() => _TopupScreenState();
}

class _TopupScreenState extends State<TopupScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String? _selectedNumber;
  int _selectedPackageIndex = -1;
  int _currentCarouselIndex = 0;
  late Future<List<String>> _savedNumbers;
  String _selectedPaymentMethod = '';

  final List<Map<String, dynamic>> _packages = [
    {'amount': '\$10', 'validity': '30 Minutes', 'bonus': '+5% Bonus'},
    {'amount': '\$20', 'validity': '60 Minutes', 'bonus': '+10% Bonus'},
    {'amount': '\$30', 'validity': '90 Minutes', 'bonus': '+15% Bonus'},
    {'amount': '\$50', 'validity': '120 Minutes', 'bonus': '+25% Bonus'},
  ];

  @override
  void initState() {
    super.initState();
    _savedNumbers = DatabaseHelper.instance.fetchPhones();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mobile Top-Up',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryMaroon,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, AppTheme.backgroundWhite],
          ),
        ),
        // Wrap the scroll view with SafeArea to add system padding
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                20, 20, 20, 30), // extra bottom padding added here
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNumberSelector(),
                const SizedBox(height: 30),
                Text('Select Package',
                    style: AppTheme.headlineStyle
                        .copyWith(color: AppTheme.primaryMaroon)),
                const SizedBox(height: 20),
                _buildPackageCarousel(),
                const SizedBox(height: 30),
                Text('Payment Method',
                    style: AppTheme.headlineStyle
                        .copyWith(color: AppTheme.primaryMaroon)),
                const SizedBox(height: 20),
                _buildPaymentMethods(),
                const SizedBox(height: 40),
                _buildTopupButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter Mobile Number',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryMaroon,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 15),
        FutureBuilder<List<String>>(
          future: _savedNumbers,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Text("Error loading contacts",
                  style: TextStyle(color: Colors.red));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Text("No saved contacts available",
                  style: TextStyle(color: Colors.grey));
            }

            List<String> phoneNumbers = snapshot.data!;

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: DropdownButtonFormField<String>(
                  value: _selectedNumber,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.phone_rounded,
                        color: AppTheme.primaryMaroon),
                  ),
                  dropdownColor: Colors.white,
                  style: TextStyle(color: AppTheme.primaryMaroon),
                  items: [
                    DropdownMenuItem(
                      value: 'new',
                      child: Text('Enter new number',
                          style: TextStyle(color: AppTheme.primaryMaroon)),
                    ),
                    ...phoneNumbers.map((number) => DropdownMenuItem(
                          value: number,
                          child: Text(number,
                              style: TextStyle(color: AppTheme.primaryMaroon)),
                        )),
                    
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedNumber = value;
                      if (value == 'new') _phoneController.clear();
                    });
                  },
                ),
              ),
            );
          },
        ),
        if (_selectedNumber == 'new')
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: TextStyle(color: AppTheme.primaryMaroon),
                decoration: InputDecoration(
                  labelText: 'Enter phone number',
                  labelStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(20),
                  prefixIcon:
                      Icon(Icons.edit_rounded, color: AppTheme.primaryMaroon),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPackageCarousel() {
  return Column(
    children: [
      CarouselSlider.builder(
        itemCount: _packages.length,
        options: CarouselOptions(
          height: 270, 
          enlargeCenterPage: true,
          autoPlay: false,
          viewportFraction: 0.55, 
          onPageChanged: (index, reason) {
            setState(() => _currentCarouselIndex = index);
          },
        ),
        itemBuilder: (context, index, realIndex) {
          return GestureDetector(
            onTap: () => setState(() => _selectedPackageIndex = index),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: _selectedPackageIndex == index ? 1.08 : 0.95, // More emphasis on selected
              child: PackageCard(
                package: _packages[index],
                isSelected: _selectedPackageIndex == index,
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 15),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _packages.asMap().entries.map((entry) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _currentCarouselIndex == entry.key ? 20 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: _currentCarouselIndex == entry.key
                  ? AppTheme.primaryMaroon
                  : Colors.grey[300],
            ),
          );
        }).toList(),
      ),
    ],
  );
}

  Widget _buildPaymentMethods() {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      mainAxisSpacing: 15,
      crossAxisSpacing: 15,
      children: [
        PaymentMethodButton(
          icon: Icons.credit_card_rounded,
          label: 'Credit Card',
          isSelected: _selectedPaymentMethod == 'credit',
          onTap: () => setState(() => _selectedPaymentMethod = 'credit'),
        ),
        PaymentMethodButton(
          icon: Icons.account_balance_wallet_rounded,
          label: 'Wallet',
          isSelected: _selectedPaymentMethod == 'wallet',
          onTap: () => setState(() => _selectedPaymentMethod = 'wallet'),
        ),
        PaymentMethodButton(
          icon: Icons.payment_rounded,
          label: 'PayPal',
          isSelected: _selectedPaymentMethod == 'paypal',
          onTap: () => setState(() => _selectedPaymentMethod = 'paypal'),
        ),
      ],
    );
  }

  Widget _buildTopupButton() {
    final isValid = _selectedPackageIndex != -1 &&
        _selectedPaymentMethod.isNotEmpty &&
        (_selectedNumber != null || _phoneController.text.isNotEmpty);

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: isValid
            ? [
                BoxShadow(
                  color: AppTheme.primaryMaroon.withOpacity(0.3),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                )
              ]
            : null,
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 18),
          backgroundColor: isValid ? AppTheme.primaryMaroon : Colors.grey[400],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        onPressed: isValid ? _confirmTopup : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Continue to Payment',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                )),
            SizedBox(width: 10),
            Icon(Icons.arrow_forward_rounded, color: Colors.white)
          ],
        ),
      ),
    );
  }

  void _confirmTopup() {
    final number =
        _selectedNumber == 'new' ? _phoneController.text : _selectedNumber;
    final package = _packages[_selectedPackageIndex];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_rounded,
                  color: AppTheme.primaryMaroon, size: 60),
              SizedBox(height: 20),
              Text('Confirm Top-Up',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryMaroon,
                  )),
              SizedBox(height: 20),
              _buildDetailRow('Number:', number ?? ''),
              _buildDetailRow('Amount:', package['amount']),
              _buildDetailRow('Payment Method:', _selectedPaymentMethod),
              SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child:
                          Text('Cancel', style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryMaroon,
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _showSuccessDialog();
                      },
                      child: Text('Confirm',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  color: Colors.grey[600], fontWeight: FontWeight.w500)),
          SizedBox(width: 10),
          Text(value,
              style: TextStyle(
                  color: AppTheme.primaryMaroon, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
              SizedBox(height: 20),
              Text('Top-Up Successful!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryMaroon,
                  )),
              SizedBox(height: 15),
              Text('Your mobile recharge has been\nprocessed successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600])),
              SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryMaroon,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text('Done',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PackageCard extends StatelessWidget {
  final Map<String, dynamic> package;
  final bool isSelected;

  const PackageCard(
      {super.key, required this.package, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            isSelected ? AppTheme.primaryMaroon : Colors.white,
            isSelected ? AppTheme.accentMaroon : Colors.white,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 15,
            offset: Offset(0, 8),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(package['amount'],
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppTheme.primaryMaroon,
                )),
            SizedBox(height: 10),
            Text(package['validity'],
                style: TextStyle(
                  fontSize: 16,
                  color: isSelected ? Colors.white70 : Colors.grey[600],
                )),
            SizedBox(height: 15),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white24
                    : AppTheme.primaryMaroon.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(package['bonus'],
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.primaryMaroon,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentMethodButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const PaymentMethodButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primaryMaroon : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 40,
                  color: isSelected ? Colors.white : AppTheme.primaryMaroon,
                ),
                const SizedBox(height: 10),
                // Wrap the Text widget with Flexible to allow it to shrink if necessary
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.primaryMaroon,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
