import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/memo_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/settings_provider.dart';
import '../services/database_service.dart';
import 'change_password_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _uploading = false;

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final xf = await picker.pickImage(source: ImageSource.gallery, maxWidth: 256, maxHeight: 256, imageQuality: 60);
    if (xf==null) return;
    setState(()=>_uploading=true);
    try {
      final bytes = await xf.readAsBytes();
      final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      final auth = context.read<AuthProvider>();
      await DatabaseService.updateUser(auth.user!.copyWith(avatarPath: b64));
      auth.refresh();
    } catch (_) {}
    if (mounted) setState(()=>_uploading=false);
  }

  @override
  Widget build(BuildContext c) {
    final auth = c.watch<AuthProvider>();
    final themeP = c.watch<ThemeProvider>();
    final settings = c.watch<SettingsProvider>();
    final u = auth.user;
    if (u==null) return const SizedBox();

    final av = u.avatarPath;
    final hasAv = av.isNotEmpty && av.startsWith('data:image');

    return Scaffold(
      appBar: AppBar(title: const Text('个人中心'), centerTitle: true),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const SizedBox(height: 20),
        Center(child: Stack(children: [
          GestureDetector(onTap: _pickAvatar, child: CircleAvatar(radius: 50, backgroundColor: Colors.blue.shade100,
            backgroundImage: hasAv ? MemoryImage(base64Decode(av.split(',').last)) : null,
            child: !hasAv ? Text(u.email[0].toUpperCase(), style: const TextStyle(fontSize: 32, color: Colors.blue)) : null)),
          if (_uploading) const Positioned.fill(child: Center(child: CircularProgressIndicator())),
          Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 16, backgroundColor: Colors.blue, child: IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.camera_alt, size: 14, color: Colors.white), onPressed: _pickAvatar))),
        ])),
        const SizedBox(height: 24),
        _section('账户设置'),
        _tile(Icons.email, '邮箱', u.email),
        _tile(Icons.lock, '修改密码', '••••••', onTap: ()=>Navigator.push(c, MaterialPageRoute(builder: (_)=>const ChangePasswordPage()))),
        const Divider(),
        _section('应用设置'),
        SwitchListTile(secondary: const Icon(Icons.notifications), title: const Text('通知提醒'), value: settings.notificationsOn, onChanged: (v)=>settings.setNotifications(v)),
        SwitchListTile(secondary: const Icon(Icons.location_on), title: const Text('位置监听'),
          value: settings.locationOn,
          onChanged: (v) {
            settings.setLocation(v);
            final mp = c.read<MemoProvider>();
            if (v) { mp.startLocation(auth.user!.id!); } else { mp.stopLocation(); }
          }),
        ListTile(leading: const Icon(Icons.brightness_6), title: const Text('主题模式'),
          trailing: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('浅色', style: TextStyle(fontSize: 11))),
              ButtonSegment(value: ThemeMode.system, label: Text('系统', style: TextStyle(fontSize: 11))),
              ButtonSegment(value: ThemeMode.dark, label: Text('深色', style: TextStyle(fontSize: 11))),
            ],
            selected: {themeP.mode},
            onSelectionChanged: (s)=>themeP.setMode(s.first),
          )),
        const Divider(),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(
          onPressed: () async {
            final ok = await showDialog<bool>(context: c, builder: (ctx)=>AlertDialog(title: const Text('退出登录'), content: const Text('确定要退出登录吗？'),
              actions: [TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('取消')), TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('退出', style:TextStyle(color:Colors.redAccent)))]));
            if (ok==true) { c.read<MemoProvider>().stopLocation(); await auth.logout(); if (c.mounted) Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_)=>const LoginPage()), (_)=>false); }
          },
          icon: const Icon(Icons.logout, color: Colors.redAccent), label: const Text('退出登录', style: TextStyle(color: Colors.redAccent)),
          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent), padding: const EdgeInsets.symmetric(vertical: 14)))),
      ]),
    );
  }

  Widget _section(String t) => Padding(padding: const EdgeInsets.only(top: 8, bottom: 4), child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 13)));
  Widget _tile(IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return ListTile(leading: Icon(icon, color: Colors.grey.shade600), title: Text(title), subtitle: Text(subtitle, style: TextStyle(color: Colors.grey.shade500)), trailing: onTap!=null?const Icon(Icons.chevron_right):null, onTap: onTap);
  }
}
