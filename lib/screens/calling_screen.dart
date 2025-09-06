import 'dart:async';

import 'package:famtok/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:siprix_voip_sdk/calls_model.dart';
import 'package:siprix_voip_sdk/siprix_voip_sdk.dart';

class CallingScreen extends StatefulWidget {
  final String displayName;
  final String phoneNumber;
  const CallingScreen({
    super.key,
    required this.displayName,
    required this.phoneNumber,
  });

  @override
  _CallingScreenState createState() => _CallingScreenState();
}

class _CallingScreenState extends State<CallingScreen>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _timerController;
  Duration _callDuration = Duration.zero;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isKeypadVisible = false;
  bool _isCallConnected = false;
  Timer? _callDurationTimer;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat();

    _timerController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    )..repeat();

    SiprixVoipSdk().callListener = CallStateListener(
      connected: (callId, from, to, withVideo) {
        setState(() {
          _isCallConnected = true;

          _callDurationTimer = Timer.periodic(Duration(seconds: 1), (timer) {
            setState(() {
              _callDuration += Duration(seconds: 1);
            });
          });
        });
      },
      terminated: (callId, statusCode) {
        _callDurationTimer?.cancel();
        _callDurationTimer = null;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
          (route) => false,
        );
      },
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myCall = context.watch<CallsModel>().switchedCall();
    if (myCall == null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
        (route) => false,
      );
    }

    return WillPopScope(
      onWillPop: () async {
        _showEndCallConfirmation();
        return false;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryMaroon.withOpacity(0.9),
                AppTheme.accentMaroon.withOpacity(0.9),
              ],
            ),
          ),
          child: Column(
            children: [
              _buildCallerInfo(),
              _buildCallStatus(),
              Spacer(),
              // if (_isKeypadVisible) _buildKeypad(),
              _buildCallControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCallerInfo() {
    final myCall = context.watch<CallsModel>().switchedCall();
    if (myCall == null) return SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            AnimatedBuilder(
              animation: _rippleController,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primaryMaroon
                            .withOpacity(0.2 * _rippleController.value),
                      ),
                    ),
                    CircleAvatar(
                      radius: 70,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 60,
                        color: AppTheme.primaryMaroon,
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 20),
            Text(
              widget.displayName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              widget.phoneNumber,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallStatus() {
    final myCall = context.watch<CallsModel>().switchedCall();
    if (myCall == null) return SizedBox.shrink();

    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      child: _isCallConnected
          ? _buildCallTimer()
          : Column(
              children: [
                Text(
                  myCall.isIncoming ? 'Incoming Call' : 'Connecting...',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                SizedBox(height: 10),
                CircularProgressIndicator(color: Colors.white),
              ],
            ),
    );
  }

  Widget _buildCallTimer() {
    return AnimatedBuilder(
      animation: _timerController,
      builder: (context, child) {
        return Text(
          _formatDuration(_callDuration),
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
  }

  Widget _buildCallControls() {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                icon: _isMuted ? Icons.mic_off : Icons.mic,
                label: 'Mute',
                isActive: _isMuted,
                onPressed: () => setState(() => _isMuted = !_isMuted),
              ),
              _buildControlButton(
                icon: Icons.dialpad,
                label: 'Keypad',
                isActive: _isKeypadVisible,
                onPressed: () =>
                    setState(() => _isKeypadVisible = !_isKeypadVisible),
              ),
              _buildControlButton(
                icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
                label: 'Speaker',
                isActive: _isSpeakerOn,
                onPressed: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
              ),
            ],
          ),
          SizedBox(height: 30),
          FloatingActionButton(
            backgroundColor: Colors.red,
            onPressed: _endCall,
            child: Icon(Icons.call_end, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Colors.white.withOpacity(isActive ? 0.3 : 0.1),
          child: IconButton(
            icon: Icon(icon, size: 28),
            color: isActive ? AppTheme.primaryMaroon : Colors.white,
            onPressed: onPressed,
          ),
        ),
        SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.white70)),
      ],
    );
  }

  Widget _buildKeypad() {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(20),
      ),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 3,
        childAspectRatio: 1.5,
        children: '1,2,3,4,5,6,7,8,9,*,0,#'.split(',').map((number) {
          return TextButton(
            onPressed: () {},
            child: Text(
              number,
              style: TextStyle(fontSize: 24, color: Colors.white),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return [if (duration.inHours > 0) hours, minutes, seconds].join(':');
  }

  Future<void> _endCall() async {
    try {
      final calls = context.read<CallsModel>();
      final callId = calls.switchedCallId + calls.length - 1;
      await SiprixVoipSdk().bye(callId);

      _callDurationTimer?.cancel();
      _callDurationTimer = null;
    } catch (e) {
      print('Error ending call: $e');
    }
  }

  void _showEndCallConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('End Call?'),
        content: Text('Are you sure you want to end the call?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _endCall();
            },
            child: Text('End Call', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
