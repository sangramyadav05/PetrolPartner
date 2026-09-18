import 'package:flutter/material.dart';

import 'src/auth/api_client.dart';
import 'src/auth/auth_api.dart';
import 'src/auth/auth_controller.dart';
import 'src/auth/secure_token_storage.dart';
import 'src/auth/session_manager.dart';
import 'src/auth/validation.dart';
import 'src/profile_vehicle/controller.dart';
import 'src/profile_vehicle/models.dart';
import 'src/profile_vehicle/profile_vehicle_api.dart';
import 'src/profile_vehicle/validation.dart';

void main() {
  late SessionManager session;
  final client = ApiClient(refreshToken: () => session.refreshSession());
  final api = AuthApi(client);
  session = SessionManager(api: api, storage: SecureTokenStorage());
  runApp(
    PetrolPartnerApp(
      controller: AuthController(session),
      profileVehicleController: ProfileVehicleController(
        ProfileVehicleApi(client),
      ),
    ),
  );
}

class PetrolPartnerApp extends StatelessWidget {
  const PetrolPartnerApp({
    super.key,
    required this.controller,
    required this.profileVehicleController,
  });

  final AuthController controller;
  final ProfileVehicleController profileVehicleController;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetrolPartner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: AuthRoot(
        controller: controller,
        profileVehicleController: profileVehicleController,
      ),
    );
  }
}

class AuthRoot extends StatefulWidget {
  const AuthRoot({
    super.key,
    required this.controller,
    required this.profileVehicleController,
  });

  final AuthController controller;
  final ProfileVehicleController profileVehicleController;

  @override
  State<AuthRoot> createState() => _AuthRootState();
}

class _AuthRootState extends State<AuthRoot> {
  @override
  void initState() {
    super.initState();
    widget.controller.session.restore().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (widget.controller.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (widget.controller.isAuthenticated) {
          return HomeScreen(
            controller: widget.controller,
            profileVehicleController: widget.profileVehicleController,
          );
        }
        return LoginScreen(controller: widget.controller);
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controller});

  final AuthController controller;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    await widget.controller.login(email.text.trim(), password.text);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome back',
      controller: widget.controller,
      form: Form(
        key: formKey,
        child: Column(
          children: [
            TextFormField(
              controller: email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: validateEmail,
            ),
            TextFormField(
              controller: password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: validatePassword,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.controller.isLoading ? null : submit,
              child: const Text('Log in'),
            ),
            TextButton(
              onPressed: widget.controller.isLoading
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            RegisterScreen(controller: widget.controller),
                      ),
                    ),
              child: const Text('Create an account'),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.controller});

  final AuthController controller;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final ok = await widget.controller.register(
      name: name.text.trim(),
      phone: phone.text.trim(),
      email: email.text.trim(),
      password: password.text,
    );
    if (!ok || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PhoneVerificationScreen(
          controller: widget.controller,
          phone: phone.text.trim(),
          email: email.text.trim(),
          password: password.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create account',
      controller: widget.controller,
      form: Form(
        key: formKey,
        child: Column(
          children: [
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) => validateRequired(value, 'Name'),
            ),
            TextFormField(
              controller: phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
              validator: validatePhone,
            ),
            TextFormField(
              controller: email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: validateEmail,
            ),
            TextFormField(
              controller: password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: validatePassword,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.controller.isLoading ? null : submit,
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({
    super.key,
    required this.controller,
    required this.phone,
    required this.email,
    required this.password,
  });

  final AuthController controller;
  final String phone;
  final String email;
  final String password;

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final otp = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    otp.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final ok = await widget.controller.verifyPhone(
      widget.phone,
      otp.text.trim(),
    );
    if (!ok || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EmailVerificationScreen(
          controller: widget.controller,
          email: widget.email,
          password: widget.password,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Verify phone',
      controller: widget.controller,
      form: Form(
        key: formKey,
        child: Column(
          children: [
            Text('Enter the OTP sent to ${widget.phone}.'),
            TextFormField(
              controller: otp,
              decoration: const InputDecoration(labelText: '6-digit OTP'),
              keyboardType: TextInputType.number,
              validator: validateOtp,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.controller.isLoading ? null : submit,
              child: const Text('Verify phone'),
            ),
            TextButton(
              onPressed: widget.controller.isLoading
                  ? null
                  : () => widget.controller.requestPhoneOtp(widget.phone),
              child: const Text('Resend OTP'),
            ),
          ],
        ),
      ),
    );
  }
}

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    super.key,
    required this.controller,
    required this.email,
    required this.password,
  });

  final AuthController controller;
  final String email;
  final String password;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final token = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    token.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final verified = await widget.controller.verifyEmail(token.text.trim());
    if (!verified || !mounted) return;
    await widget.controller.loginAfterVerification(
      widget.email,
      widget.password,
    );
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Verify email',
      controller: widget.controller,
      form: Form(
        key: formKey,
        child: Column(
          children: [
            Text('Verify ${widget.email} using the development email token.'),
            TextFormField(
              controller: token,
              decoration: const InputDecoration(
                labelText: 'Verification token',
              ),
              validator: (value) => validateRequired(value, 'Token'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.controller.isLoading ? null : submit,
              child: const Text('Verify email'),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.profileVehicleController,
  });

  final AuthController controller;
  final ProfileVehicleController profileVehicleController;

  @override
  Widget build(BuildContext context) {
    final user = controller.user!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('PetrolPartner'),
        actions: [
          IconButton(
            onPressed: controller.isLoading ? null : controller.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Authenticated home placeholder',
            style: TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 20),
          Text('Name: ${user.name}'),
          Text('Email: ${user.email}'),
          Text('Phone verified: ${user.phoneVerified}'),
          Text('Email verified: ${user.emailVerified}'),
          Text('Account status: ${user.accountStatus}'),
          Text('Role: ${user.role}'),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    ProfileScreen(controller: profileVehicleController),
              ),
            ),
            child: const Text('Profile'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    VehiclesScreen(controller: profileVehicleController),
              ),
            ),
            child: const Text('My vehicles'),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.controller});

  final ProfileVehicleController controller;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final image = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.loadProfile().then((_) {
      if (mounted && widget.controller.profile != null) {
        image.text = widget.controller.profile!.profileImage ?? '';
      }
    });
  }

  @override
  void dispose() {
    image.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (validateProfileImage(image.text) != null) return;
    await widget.controller.updateProfile(image.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => FeatureScaffold(
        title: 'Profile',
        controller: widget.controller,
        child: widget.controller.profile == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                children: [
                  Text('Name: ${widget.controller.profile!.name}'),
                  Text('Email: ${widget.controller.profile!.email}'),
                  Text('Phone: ${widget.controller.profile!.phone}'),
                  Text(
                    'Phone verified: ${widget.controller.profile!.phoneVerified}',
                  ),
                  Text(
                    'Email verified: ${widget.controller.profile!.emailVerified}',
                  ),
                  Text('Rating: ${widget.controller.profile!.rating}'),
                  Text(
                    'Completed rides: ${widget.controller.profile!.completedRides}',
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: image,
                    decoration: const InputDecoration(
                      labelText: 'Profile image reference',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: widget.controller.isLoading ? null : save,
                    child: const Text('Save profile'),
                  ),
                ],
              ),
      ),
    );
  }
}

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key, required this.controller});

  final ProfileVehicleController controller;

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadVehicles();
  }

  Future<void> addVehicle() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VehicleFormScreen(controller: widget.controller),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => FeatureScaffold(
        title: 'My vehicles',
        controller: widget.controller,
        floatingActionButton: FloatingActionButton(
          onPressed: widget.controller.isLoading ? null : addVehicle,
          child: const Icon(Icons.add),
        ),
        child: widget.controller.vehicles.isEmpty && widget.controller.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                children: [
                  for (final vehicle in widget.controller.vehicles)
                    ListTile(
                      title: Text('${vehicle.make} ${vehicle.model}'),
                      subtitle: Text(
                        '${vehicle.vehicleType.label} • ${vehicle.registrationNumber} • ${vehicle.mileage} km/l${vehicle.isActive ? '' : ' • Inactive'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VehicleDetailsScreen(
                            controller: widget.controller,
                            vehicle: vehicle,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class VehicleDetailsScreen extends StatelessWidget {
  const VehicleDetailsScreen({
    super.key,
    required this.controller,
    required this.vehicle,
  });

  final ProfileVehicleController controller;
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return FeatureScaffold(
      title: 'Vehicle details',
      controller: controller,
      child: ListView(
        children: [
          Text('Type: ${vehicle.vehicleType.label}'),
          Text('Make: ${vehicle.make}'),
          Text('Model: ${vehicle.model}'),
          Text('Registration: ${vehicle.registrationNumber}'),
          Text('Mileage: ${vehicle.mileage} km/l'),
          Text('Verification: ${vehicle.verificationStatus}'),
          Text('Active: ${vehicle.isActive}'),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    VehicleFormScreen(controller: controller, vehicle: vehicle),
              ),
            ),
            child: const Text('Edit vehicle'),
          ),
          if (vehicle.isActive)
            FilledButton.tonal(
              onPressed: () async {
                await controller.deactivateVehicle(vehicle.id);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Deactivate vehicle'),
            ),
        ],
      ),
    );
  }
}

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, required this.controller, this.vehicle});

  final ProfileVehicleController controller;
  final Vehicle? vehicle;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final formKey = GlobalKey<FormState>();
  late VehicleType type;
  late final TextEditingController make;
  late final TextEditingController model;
  late final TextEditingController registration;
  late final TextEditingController mileage;

  bool get isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    type = vehicle?.vehicleType ?? VehicleType.car;
    make = TextEditingController(text: vehicle?.make ?? '');
    model = TextEditingController(text: vehicle?.model ?? '');
    registration = TextEditingController(
      text: vehicle?.registrationNumber ?? '',
    );
    mileage = TextEditingController(text: vehicle?.mileage.toString() ?? '');
  }

  @override
  void dispose() {
    make.dispose();
    model.dispose();
    registration.dispose();
    mileage.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final parsedMileage = double.parse(mileage.text.trim());
    final result = isEditing
        ? await widget.controller.updateVehicle(
            widget.vehicle!.id,
            vehicleType: type,
            make: make.text.trim(),
            model: model.text.trim(),
            mileage: parsedMileage,
          )
        : await widget.controller.createVehicle(
            vehicleType: type,
            make: make.text.trim(),
            model: model.text.trim(),
            registrationNumber: registration.text.trim(),
            mileage: parsedMileage,
          );
    if (result != null && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FeatureScaffold(
      title: isEditing ? 'Edit vehicle' : 'Add vehicle',
      controller: widget.controller,
      child: Form(
        key: formKey,
        child: ListView(
          children: [
            DropdownButtonFormField<VehicleType>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Vehicle type'),
              items: VehicleType.values
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(value.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => type = value!),
            ),
            TextFormField(
              controller: make,
              decoration: const InputDecoration(labelText: 'Make'),
              validator: (value) => validateVehicleText(value, 'Make'),
            ),
            TextFormField(
              controller: model,
              decoration: const InputDecoration(labelText: 'Model'),
              validator: (value) => validateVehicleText(value, 'Model'),
            ),
            if (!isEditing)
              TextFormField(
                controller: registration,
                decoration: const InputDecoration(
                  labelText: 'Registration number',
                ),
                validator: validateRegistration,
              ),
            TextFormField(
              controller: mileage,
              decoration: const InputDecoration(labelText: 'Mileage (km/l)'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: validateMileage,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.controller.isLoading ? null : save,
              child: const Text('Save vehicle'),
            ),
          ],
        ),
      ),
    );
  }
}

class FeatureScaffold extends StatelessWidget {
  const FeatureScaffold({
    super.key,
    required this.title,
    required this.controller,
    required this.child,
    this.floatingActionButton,
  });

  final String title;
  final ProfileVehicleController controller;
  final Widget child;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: floatingActionButton,
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.error != null)
                Text(
                  controller.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (controller.isLoading) const LinearProgressIndicator(),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.controller,
    required this.form,
  });

  final String title;
  final AuthController controller;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.error != null)
                Text(
                  controller.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (controller.isLoading) const LinearProgressIndicator(),
              form,
            ],
          ),
        ),
      ),
    );
  }
}
