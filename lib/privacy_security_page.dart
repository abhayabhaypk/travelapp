import 'package:flutter/material.dart';

class PrivacyAndSecurityPage extends StatefulWidget {
  const PrivacyAndSecurityPage({super.key});

  @override
  State<PrivacyAndSecurityPage> createState() => _PrivacyAndSecurityPageState();
}

class _PrivacyAndSecurityPageState extends State<PrivacyAndSecurityPage> {
  bool _locationEnabled = true;
  bool _biometricsEnabled = false;
  bool _dataCollection = true;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Privacy & Security', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        children: [
          _buildSection(
            title: 'Privacy',
            children: [
              SwitchListTile(
                title: const Text('Location Services'),
                subtitle: const Text('Allow app to access your location'),
                value: _locationEnabled,
                onChanged: (value) => setState(() => _locationEnabled = value),
              ),
              SwitchListTile(
                title: const Text('Data Collection'),
                subtitle: const Text('Help improve app by sharing usage data'),
                value: _dataCollection,
                onChanged: (value) => setState(() => _dataCollection = value),
              ),
            ],
          ),
          _buildSection(
            title: 'Security',
            children: [
              SwitchListTile(
                title: const Text('Biometric Authentication'),
                subtitle: const Text('Use fingerprint or face ID to login'),
                value: _biometricsEnabled,
                onChanged: (value) => setState(() => _biometricsEnabled = value),
              ),
              ListTile(
                title: const Text('Change Password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // TODO: Implement password change
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password change - coming soon')),
                  );
                },
              ),
              ListTile(
                title: const Text('Two-Factor Authentication'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // TODO: Implement 2FA
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('2FA - coming soon')),
                  );
                },
              ),
            ],
          ),
          _buildSection(
            title: 'Data',
            children: [
              ListTile(
                title: const Text('Clear Search History'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear Search History'),
                      content: const Text('Are you sure you want to clear your search history?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('CANCEL'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Search history cleared')),
                            );
                          },
                          child: const Text('CLEAR'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ListTile(
                title: const Text('Download My Data'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Data download - coming soon')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}