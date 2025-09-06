import 'package:flutter/material.dart';
import 'package:famtok/db/database_helper.dart';

class ContactSearchDelegate extends SearchDelegate<Map<String, dynamic>> {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, {}); 
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildContactList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildContactList();
  }

  Widget _buildContactList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseHelper.instance.searchContacts(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('No contacts found'));
        }

        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final contact = snapshot.data![index];
            return ListTile(
              title: Text(contact['name']),
              subtitle: Text(contact['phone']),
              onTap: () {
                close(context, contact); 
              },
            );
          },
        );
      },
    );
  }
}
