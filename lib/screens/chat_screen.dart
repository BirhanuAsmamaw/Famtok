import 'package:flutter/material.dart';
import 'package:famtok/app_theme.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Coming Soon', style: TextStyle(fontSize: 24)),
    );
    // return ListView.separated(
    //   padding: EdgeInsets.all(16),
    //   itemCount: 10,
    //   separatorBuilder: (context, index) => Divider(height: 1),
    //   itemBuilder: (context, index) => ListTile(
    //     leading: CircleAvatar(
    //       radius: 25,
    //       backgroundColor: AppTheme.primaryMaroon,
    //       child: Text('${index + 1}', style: TextStyle(color: Colors.white)),
    //     ),
    //     title: Text('Contact ${index + 1}'),
    //     subtitle: Text('Last message...', overflow: TextOverflow.ellipsis),
    //     trailing: Column(
    //       mainAxisAlignment: MainAxisAlignment.center,
    //       children: [
    //         Text('10:30 AM', style: TextStyle(fontSize: 12)),
    //         SizedBox(height: 4),
    //         Container(
    //           padding: EdgeInsets.all(4),
    //           decoration: BoxDecoration(
    //             color: AppTheme.goldAccent,
    //             shape: BoxShape.circle,
    //           ),
    //           child: Text('2', style: TextStyle(fontSize: 12)),
    //         ),
    //       ],
    //     ),
    //     onTap: () {},
    //   ),
    // );
  }
}
