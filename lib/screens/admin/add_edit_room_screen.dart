// screens/admin/add_edit_room_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../../cubit/admin/admin_dashboard_cubit.dart';
import '../../models/room_model.dart';
import '../../widgets/custom_elevated_button.dart';
import '../../widgets/custom_text_field.dart';

// Pass `room` to edit an existing one; omit it to create a new room.
class AddEditRoomScreen extends StatefulWidget {
  final RoomModel? room;
  const AddEditRoomScreen({super.key, this.room});

  bool get isEditing => room != null;

  @override
  State<AddEditRoomScreen> createState() => _AddEditRoomScreenState();
}

class _AddEditRoomScreenState extends State<AddEditRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _capacityController;
  late final TextEditingController _floorController;
  late final TextEditingController _equipmentController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final room = widget.room;
    _nameController = TextEditingController(text: room?.name ?? '');
    _capacityController = TextEditingController(
      text: room != null ? '${room.capacity}' : '',
    );
    _floorController = TextEditingController(
      text: room != null ? '${room.floor}' : '',
    );
    _equipmentController = TextEditingController(
      text: room?.equipment.join(', ') ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _capacityController.dispose();
    _floorController.dispose();
    _equipmentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final equipment = _equipmentController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final room = RoomModel(
      id: widget.room?.id ?? '',
      name: _nameController.text.trim(),
      capacity: int.parse(_capacityController.text.trim()),
      floor: int.parse(_floorController.text.trim()),
      equipment: equipment,
    );

    final cubit = context.read<AdminDashboardCubit>();
    try {
      if (widget.isEditing) {
        await cubit.updateRoom(room);
      } else {
        await cubit.addRoom(room);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the room. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? 'Edit room' : 'Add room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Room name', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _nameController,
                hintText: 'Meeting Room A',
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a room name'
                    : null,
              ),
              const SizedBox(height: 16),
              Text('Capacity', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _capacityController,
                hintText: '6',
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n <= 0) {
                    return 'Enter a valid number of seats';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Floor', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _floorController,
                hintText: '2',
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 0) return 'Enter a valid floor number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Equipment', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _equipmentController,
                hintText: 'TV, Whiteboard, Video Conference',
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Separate items with a comma',
                  style: AppTextStyles.small,
                ),
              ),
              const SizedBox(height: 28),
              CustomElevatedButton(
                text: widget.isEditing ? 'Save changes' : 'Add room',
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
