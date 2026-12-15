import 'package:flutter/material.dart';
import 'package:dio_fluter/model/contact_model.dart';
import 'package:dio_fluter/services/api_services.dart';
import 'package:dio_fluter/view/widget/contact_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiServices _dataService = ApiServices();
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _numberCtl = TextEditingController();
  String _result = '-';
  List<ContactsModel> contactMdl = [];
  ContactResponse? ctRes;
  bool isEdit = false;
  String idContact = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    refreshContactList();
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _numberCtl.dispose();
    super.dispose();
  }

  void displaySnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> refreshContactList() async {
    final users = await _dataService.getAllContact();
    if (!mounted) return;
    setState(() {
      contactMdl.clear();
      if (users != null) {
        contactMdl.addAll(users.toList().reversed);
      }
    });
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama harus diisi';
    }
    if (value.trim().length < 4) {
      return 'Masukkan minimal 4 karakter';
    }
    return null;
  }

  String? _validatePhoneNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nomor HP harus diisi';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
      return 'Nomor HP harus berisi angka';
    }
    return null;
  }

  void _showDeleteConfirmationDialog(String id, String nama) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Apakah Anda yakin ingin menghapus data $nama?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final res = await _dataService.deleteContact(id);
                if (!mounted) return;
                setState(() {
                  ctRes = res;
                  _result = res?.message ?? 'Gagal menghapus data';
                });
                await refreshContactList();
              },
              child: const Text('DELETE'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildListContact() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final ctList = contactMdl[index];
        return Card(
          child: ListTile(
            title: Text(ctList.namaKontak),
            subtitle: Text(ctList.nomorHp),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () async {
                    final contacts =
                        await _dataService.getSingleContact(ctList.id);
                    if (!mounted) return;
                    setState(() {
                      if (contacts != null) {
                        _nameCtl.text = contacts.namaKontak;
                        _numberCtl.text = contacts.nomorHp;
                        isEdit = true;
                        idContact = contacts.id;
                      } else {
                        _nameCtl.text = ctList.namaKontak;
                        _numberCtl.text = ctList.nomorHp;
                        isEdit = true;
                        idContact = ctList.id;
                      }
                    });
                  },
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () {
                    _showDeleteConfirmationDialog(ctList.id, ctList.namaKontak);
                  },
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10.0),
      itemCount: contactMdl.length,
    );
  }

  Widget hasilCard(BuildContext context) {
    return Column(
      children: [
        if (ctRes != null)
          ContactCard(ctRes: ctRes!)
        else
          Text(_result),
      ],
    );
  }

  Future<void> _submitForm() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      displaySnackbar('Periksa kembali input Nama dan Nomor HP');
      return;
    }

    setState(() {
      isLoading = true;
    });

    final postModel = ContactInput(
      namaKontak: _nameCtl.text.trim(),
      nomorHp: _numberCtl.text.trim(),
    );

    ContactResponse? res;
    if (isEdit) {
      res = await _dataService.putContact(idContact, postModel);
    } else {
      res = await _dataService.postContact(postModel);
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
      ctRes = res;
      _result = res?.message ?? 'Tidak ada respon dari server';
      if (res != null) {
        isEdit = false;
        idContact = '';
        _nameCtl.clear();
        _numberCtl.clear();
      }
    });

    if (res == null) {
      displaySnackbar('Gagal menyimpan data. Cek log / koneksi API.');
    }

    await refreshContactList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts API'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtl,
                validator: _validateName,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Nama',
                  suffixIcon: IconButton(
                    onPressed: _nameCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _numberCtl,
                validator: _validatePhoneNumber,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Nomor HP',
                  suffixIcon: IconButton(
                    onPressed: _numberCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8.0,
                    children: [
                      ElevatedButton(
                        onPressed: isLoading ? null : _submitForm,
                        child: Text(
                          isLoading
                              ? 'PROSES...'
                              : (isEdit ? 'UPDATE' : 'POST'),
                        ),
                      ),
                      if (isEdit)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            _nameCtl.clear();
                            _numberCtl.clear();
                            setState(() {
                              isEdit = false;
                              idContact = '';
                            });
                          },
                          child: const Text('Cancel Update'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              hasilCard(context),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await refreshContactList();
                      },
                      child: const Text('Refresh Data'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              const Text(
                'List Contact',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20.0,
                ),
              ),
              const SizedBox(height: 8.0),
              Expanded(
                child: contactMdl.isEmpty
                    ? const Center(child: Text('Data kosong'))
                    : _buildListContact(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}