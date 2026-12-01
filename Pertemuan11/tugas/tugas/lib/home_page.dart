import 'package:flutter/material.dart';
import 'data_service.dart';
import 'user_card.dart';
import 'user_update_card.dart' as update_card;

class User {
  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        email: json['email'] as String? ?? '',
        firstName: json['first_name'] as String? ?? '',
        lastName: json['last_name'] as String? ?? '',
        avatar: json['avatar'] as String? ?? '',
      );
}

class UserCreate {
  const UserCreate({required this.name, required this.job});

  final String name;
  final String job;

  factory UserCreate.fromJson(Map<String, dynamic> json) => UserCreate(
        name: json['name'] as String,
        job: json['job'] as String,
      );

  Map<String, dynamic> toJson() => {'name': name, 'job': job};
}

class UserUpdate {
  const UserUpdate({required this.name, required this.job});

  final String name;
  final String job;

  Map<String, dynamic> toJson() => {'name': name, 'job': job};
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DataService _dataService = DataService();
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _jobCtl = TextEditingController();

  String _result = '-';
  List<User> _users = [];
  UserCreate? usCreate;
  UserUpdate? usUpdate;

  @override
  void dispose() {
    _nameCtl.dispose();
    _jobCtl.dispose();
    super.dispose();
  }

  void displaySnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildListUser() {
    return ListView.separated(
      itemCount: _users.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10.0),
      itemBuilder: (context, index) {
        final user = _users[index];
        return Card(
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(20.0),
              child: Image.network(user.avatar),
            ),
            title: Text('${user.firstName} ${user.lastName}'),
            subtitle: Text(user.email),
          ),
        );
      },
    );
  }

  Widget hasilCard(BuildContext context) {
    return Column(
      children: [
        if (usCreate != null)
          UserCard(usrCreate: usCreate!)
        else if (usUpdate != null)
          update_card.UserUpdateCard(
            usrUpdate: update_card.UserUpdate(
              name: usUpdate!.name,
              job: usUpdate!.job,
            ),
          )
        else
          const Text('no data'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('REST API (DIO)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameCtl,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _nameCtl.clear(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _jobCtl,
                decoration: InputDecoration(
                  labelText: 'Job',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _jobCtl.clear(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final res = await _dataService.getUsers();
                        if (res != null) {
                          setState(() {
                            _users.clear();
                            usCreate = null;
                            usUpdate = null;
                            _result = res.toString();
                          });
                        } else {
                          displaySnackbar('Failed to get data');
                        }
                      },
                      child: const Text('GET'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_nameCtl.text.isEmpty || _jobCtl.text.isEmpty) {
                          displaySnackbar('Semua field harus diisi');
                          return;
                        }

                        final postModel = UserCreate.fromJson({
                          'name': _nameCtl.text,
                          'job': _jobCtl.text,
                        });

                        UserCreate? res = await _dataService.postUser(postModel);

                        setState(() {
                          _users.clear();
                          usUpdate = null;
                          _result = res.toString();
                          usCreate = res;
                          _nameCtl.clear();
                          _jobCtl.clear();
                        });
                      },
                      child: const Text('POST'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_nameCtl.text.isEmpty || _jobCtl.text.isEmpty) {
                          displaySnackbar('Semua field harus diisi');
                          return;
                        }

                        final updateModel = UserUpdate(
                          name: _nameCtl.text,
                          job: _jobCtl.text,
                        );

                        UserUpdate? res =
                            await _dataService.putUser('3', updateModel);

                        setState(() {
                          _users.clear();
                          usCreate = null;
                          _result = res.toString();
                          usUpdate = res;
                          _nameCtl.clear();
                          _jobCtl.clear();
                        });
                      },
                      child: const Text('PUT'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final res = await _dataService.deleteUser('4');
                        setState(() {
                          _users.clear();
                          usCreate = null;
                          usUpdate = null;
                          _result = res.toString();
                        });
                      },
                      child: const Text('DELETE'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(
                      onPressed: () async {
                        final users = await _dataService.getUserModel();
                        if (users == null) {
                          displaySnackbar('Failed to get data');
                          return;
                        }
                        setState(() {
                          usCreate = null;
                          usUpdate = null;
                          _users = users.map(User.fromJson).toList();
                        });
                      },
                      child: const Text('Model Class User Example'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _result = '-';
                          _users.clear();
                          usCreate = null;
                          usUpdate = null;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Result',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _users.isEmpty ? Text(_result) : _buildListUser(),
              ),
              const SizedBox(height: 8),
              hasilCard(context),
            ],
          ),
        ),
      ),
    );
  }
}