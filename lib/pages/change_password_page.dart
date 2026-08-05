import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});
  @override State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _old = TextEditingController(), _new = TextEditingController(), _confirm = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (_new.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('两次输入的新密码不一致'), backgroundColor: Colors.redAccent));
      return;
    }
    if (_new.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('新密码不能少于6位'), backgroundColor: Colors.redAccent));
      return;
    }
    setState(()=>_loading=true);
    final ok = await context.read<AuthProvider>().changePassword(_old.text, _new.text);
    setState(()=>_loading=false);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('密码修改成功'), backgroundColor: Colors.green));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('旧密码不正确'), backgroundColor: Colors.redAccent));
    }
  }

  @override Widget build(BuildContext c) {
    return Scaffold(appBar: AppBar(title: const Text('修改密码')),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
        TextField(controller: _old, obscureText: true, decoration: InputDecoration(labelText: '旧密码', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 16),
        TextField(controller: _new, obscureText: true, decoration: InputDecoration(labelText: '新密码（至少6位）', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 16),
        TextField(controller: _confirm, obscureText: true, decoration: InputDecoration(labelText: '确认新密码', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
          onPressed: _loading?null:_submit,
          style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          child: _loading?const CircularProgressIndicator():const Text('确认修改', style:TextStyle(fontSize:16)))),
      ])),
    );
  }

  @override void dispose() { _old.dispose(); _new.dispose(); _confirm.dispose(); super.dispose(); }
}
