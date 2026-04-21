import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../services/db_helper.dart';

class UserDetailScreen extends StatefulWidget {
  final UserModel user;
  UserDetailScreen({required this.user});

  @override
  _UserDetailScreenState createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _dobController;
  late TextEditingController _countryController;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _passwordController = TextEditingController(text: widget.user.password);
    _dobController = TextEditingController(text: widget.user.dob);
    _countryController = TextEditingController(text: widget.user.country);
    _imagePath = widget.user.imagePath;
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _imagePath = pickedFile.path);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: Color(0xFF2E2E5D)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  void _showCountryPicker() {
    final List<String> countries = ["Vietnam", "Nigeria", "United States", "Japan", "Korea", "Singapore"];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Select Country"),
          content: Container(
            width: double.minPositive,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: countries.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(countries[index]),
                  onTap: () {
                    setState(() => _countryController.text = countries[index]);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Edit Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundImage: _imagePath != null && _imagePath!.isNotEmpty 
                        ? FileImage(File(_imagePath!)) 
                        : null,
                      child: (_imagePath == null || _imagePath!.isEmpty) 
                        ? Icon(Icons.person, size: 65) 
                        : null,
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: IconButton(
                          icon: Icon(Icons.camera_alt, color: Color(0xFF2E2E5D)),
                          onPressed: _pickImage,
                        ),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 30),
              _buildField("Name", _nameController, "Name"),
              _buildField("Email", _emailController, "Email"),
              _buildField("Password", _passwordController, "Password", isPassword: true),
              _buildField("Date of Birth", _dobController, "Date of Birth", isDropdown: true, onTap: () => _selectDate(context)),
              _buildField("Country/Region", _countryController, "Country", isDropdown: true, onTap: () => _showCountryPicker()),
              SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF2E2E5D),
                  minimumSize: Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    widget.user.name = _nameController.text;
                    widget.user.email = _emailController.text;
                    widget.user.password = _passwordController.text;
                    widget.user.dob = _dobController.text;
                    widget.user.country = _countryController.text;
                    widget.user.imagePath = _imagePath ?? "";
                    
                    await DBHelper().updateUser(widget.user);
                    Navigator.pop(context, true);
                  }
                },
                child: Text("Save changes", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, String hint, 
      {bool isPassword = false, bool isDropdown = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: isPassword,
            readOnly: isDropdown,
            onTap: onTap,
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: isDropdown ? Icon(Icons.keyboard_arrow_down) : null,
              contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey[200]!)),
            ),
            validator: (value) => value!.isEmpty ? "Không được để trống" : null,
          ),
        ],
      ),
    );
  }
}