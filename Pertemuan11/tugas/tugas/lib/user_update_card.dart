import 'package:flutter/material.dart';

class UserUpdate {
  final String? name;
  final String? job;
  final String? updatedAt;

  const UserUpdate({this.name, this.job, this.updatedAt});
}

class UserUpdateCard extends StatelessWidget {
  final UserUpdate usrUpdate;

  const UserUpdateCard({super.key, required this.usrUpdate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      width: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.orange[200],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 85,
                child: Text(
                  'Name',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(child: Text(': ${usrUpdate.name}')),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 85,
                child: Text(
                  'Job',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(child: Text(': ${usrUpdate.job}')),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 85,
                child: Text(
                  'Updated At',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(child: Text(': ${usrUpdate.updatedAt ?? '-'}')),
            ],
          ),
        ],
      ),
    );
  }
}