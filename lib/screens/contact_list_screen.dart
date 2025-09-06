import 'package:flutter/material.dart';
import 'package:famtok/db/database_helper.dart';
import 'add_contacts_screen.dart';
import 'package:famtok/app_theme.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  _ContactListScreenState createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  final _dbHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> _contacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final data = await _dbHelper.getContacts();
    setState(() {
      _contacts = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteContact(int id, int index) async {
    final deletedContact = _contacts[index];

    // Remove from UI first
    setState(() => _contacts.removeAt(index));

    // Show undo snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Contact deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () async {
            await _dbHelper.insertContact(deletedContact);
            _loadContacts();
          },
        ),
        duration: Duration(seconds: 2),
      ),
    );

    // Delete from database
    await _dbHelper.deleteContact(id);
  }

  Future<void> _navigateToAddContact() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddContactScreen()),
    );
    _loadContacts(); // Refresh list after adding new contact
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Contacts'),
        backgroundColor: AppTheme.primaryMaroon,
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _navigateToAddContact,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryMaroon,
        onPressed: _navigateToAddContact,
        child: Icon(Icons.add),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _contacts.isEmpty
              ? Center(child: Text('No contacts found. Add one!'))
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _contacts.length,
                  itemBuilder: (context, index) {
                    final contact = _contacts[index];
                    return Dismissible(
                      key: Key(contact['id'].toString()),
                      background: Container(color: Colors.red),
                      direction: DismissDirection.endToStart,
                      onDismissed: (direction) =>
                          _deleteContact(contact['id'], index),
                      child: Card(
                        elevation: 2,
                        margin: EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryMaroon,
                            child: Text(
                              contact['name']?.isNotEmpty ?? false
                                  ? contact['name'][0].toUpperCase()
                                  : '#',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            contact['name']?.isNotEmpty ?? false
                                ? contact['name']
                                : 'No Name',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(contact['phone']),
                          trailing:
                              Icon(Icons.chevron_right, color: Colors.grey),
                          onTap: () {
                            // Add contact details/edit screen navigation
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
