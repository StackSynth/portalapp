import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/hotel_theme.dart';
import '../widgets/hotel_ui.dart';

class AddRoomScreen extends StatefulWidget {
  const AddRoomScreen({super.key});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  static const _categories = [
    'Single',
    'Double',
    'Garden Queen',
    'Deluxe King',
    'Family Room',
    'Twin Room',
    'Executive Suite',
  ];

  static const _amenities = [
    'Wi-Fi',
    'Air Conditioning',
    'Television',
    'Attached Bathroom',
    'Balcony',
    'Room Service',
    'Hot Water',
    'Free Parking',
  ];

  final _formKey = GlobalKey<FormState>();
  final _roomNumberController = TextEditingController();
  final _roomNameController = TextEditingController();
  final _capacityController = TextEditingController();
  final _priceController = TextEditingController();
  final _extraGuestChargeController = TextEditingController();
  final _weekendPriceController = TextEditingController();
  final _totalRoomsController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();
  final Set<String> _selectedAmenities = {};
  final List<Uint8List> _images = [];

  String? _category;
  bool _hasAc = true;
  bool _isAvailable = true;
  bool _isPickingImages = false;

  @override
  void dispose() {
    _roomNumberController.dispose();
    _roomNameController.dispose();
    _capacityController.dispose();
    _priceController.dispose();
    _extraGuestChargeController.dispose();
    _weekendPriceController.dispose();
    _totalRoomsController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to room management',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Add Rooms'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ScreenHeading(
                    title: 'Create a room',
                    subtitle: 'Add the details guests and staff need to know.',
                  ),
                  const SizedBox(height: 18),
                  _section(
                    context,
                    title: 'Basic room details',
                    subtitle: 'Set the room identity and guest capacity.',
                    child: Column(
                      children: [
                        _responsiveRow(
                          _textField(
                            context: context,
                            label: 'Room number',
                            controller: _roomNumberController,
                            icon: Icons.tag_rounded,
                            validator: (value) =>
                                _required(value, 'Room number'),
                          ),
                          _textField(
                            context: context,
                            label: 'Room name',
                            controller: _roomNameController,
                            icon: Icons.bed_outlined,
                            validator: (value) => _required(value, 'Room name'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _responsiveRow(
                          _categoryField(context),
                          _acSelector(context),
                        ),
                        const SizedBox(height: 14),
                        _textField(
                          context: context,
                          label: 'Maximum guest capacity',
                          controller: _capacityController,
                          icon: Icons.people_outline_rounded,
                          keyboardType: TextInputType.number,
                          validator: _validatePositiveInteger,
                        ),
                      ],
                    ),
                  ),
                  _section(
                    context,
                    title: 'Pricing',
                    subtitle: 'Enter the nightly rate and optional surcharges.',
                    child: Column(
                      children: [
                        _responsiveRow(
                          _textField(
                            context: context,
                            label: 'Price per night',
                            controller: _priceController,
                            icon: Icons.currency_rupee_rounded,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (value) => _validateAmount(
                              value,
                              label: 'Price per night',
                              isRequired: true,
                              mustBePositive: true,
                            ),
                          ),
                          _textField(
                            context: context,
                            label: 'Extra guest charges',
                            controller: _extraGuestChargeController,
                            icon: Icons.person_add_alt_1_rounded,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (value) => _validateAmount(
                              value,
                              label: 'Extra guest charges',
                              isRequired: false,
                              mustBePositive: false,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _textField(
                          context: context,
                          label: 'Weekend price (optional)',
                          controller: _weekendPriceController,
                          icon: Icons.weekend_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) => _validateAmount(
                            value,
                            label: 'Weekend price',
                            isRequired: false,
                            mustBePositive: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _section(
                    context,
                    title: 'Room inventory',
                    subtitle: 'Set how many rooms are available to manage.',
                    child: Column(
                      children: [
                        _responsiveRow(
                          _textField(
                            context: context,
                            label: 'Total number of rooms',
                            controller: _totalRoomsController,
                            icon: Icons.meeting_room_outlined,
                            keyboardType: TextInputType.number,
                            validator: _validatePositiveInteger,
                          ),
                          _availabilitySelector(context),
                        ),
                      ],
                    ),
                  ),
                  _section(
                    context,
                    title: 'Room facilities',
                    subtitle: 'Select all amenities included with this room.',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final amenity in _amenities)
                          FilterChip(
                            label: Text(amenity),
                            selected: _selectedAmenities.contains(amenity),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedAmenities.add(amenity);
                                } else {
                                  _selectedAmenities.remove(amenity);
                                }
                              });
                            },
                            selectedColor: colors.accent.withValues(alpha: .18),
                            checkmarkColor: colors.accent,
                            side: BorderSide(
                              color: _selectedAmenities.contains(amenity)
                                  ? colors.accent.withValues(alpha: .55)
                                  : colors.border,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _section(
                    context,
                    title: 'Room description',
                    subtitle: 'Add helpful details about the room.',
                    child: _textField(
                      context: context,
                      label: 'Description (optional)',
                      controller: _descriptionController,
                      icon: Icons.notes_rounded,
                      maxLines: 4,
                      minLines: 3,
                    ),
                  ),
                  _section(
                    context,
                    title: 'Room images',
                    subtitle:
                        'Choose photos from this device. Images stay here.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: colors.input,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colors.border),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 34,
                                color: colors.accent,
                              ),
                              const SizedBox(height: 9),
                              Text(
                                'Show off this room',
                                style: TextStyle(
                                  color: colors.heading,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Select one or more images to preview.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: colors.secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _isPickingImages
                                    ? null
                                    : _pickImages,
                                icon: _isPickingImages
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.upload_rounded),
                                label: Text(
                                  _isPickingImages
                                      ? 'Opening photos...'
                                      : 'Add images',
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colors.accent,
                                  side: BorderSide(color: colors.accent),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_images.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _imagePreviews(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _resetForm,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Reset'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.secondaryText,
                          side: BorderSide(color: colors.border),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text(
                        'Save Room',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.accent,
                        foregroundColor: colors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: HotelCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: colors.heading,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: colors.secondaryText, fontSize: 11),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _responsiveRow(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 14), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 14),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  Widget _textField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return TextFormField(
      key: ValueKey('room-field-${label.toLowerCase().replaceAll(' ', '-')}'),
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      decoration: _inputDecoration(context, label, icon),
    );
  }

  Widget _categoryField(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: const ValueKey('room-category'),
      initialValue: _category,
      isExpanded: true,
      validator: (value) => value == null ? 'Choose a room category.' : null,
      decoration: _inputDecoration(
        context,
        'Room category',
        Icons.category_outlined,
      ),
      items: [
        for (final category in _categories)
          DropdownMenuItem(value: category, child: Text(category)),
      ],
      onChanged: (value) => setState(() => _category = value),
    );
  }

  Widget _acSelector(BuildContext context) {
    return _choiceField(
      context,
      label: 'Air conditioning',
      child: SegmentedButton<bool>(
        segments: const [
          ButtonSegment(
            value: true,
            label: Text('AC'),
            icon: Icon(Icons.ac_unit_rounded),
          ),
          ButtonSegment(
            value: false,
            label: Text('Non-AC'),
            icon: Icon(Icons.air_rounded),
          ),
        ],
        selected: {_hasAc},
        showSelectedIcon: false,
        onSelectionChanged: (selection) =>
            setState(() => _hasAc = selection.first),
      ),
    );
  }

  Widget _availabilitySelector(BuildContext context) {
    return _choiceField(
      context,
      label: 'Room availability',
      child: SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Available')),
          ButtonSegment(value: false, label: Text('Unavailable')),
        ],
        selected: {_isAvailable},
        showSelectedIcon: false,
        onSelectionChanged: (selection) =>
            setState(() => _isAvailable = selection.first),
      ),
    );
  }

  Widget _choiceField(
    BuildContext context, {
    required String label,
    required Widget child,
  }) {
    final colors = HotelThemeColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: TextStyle(color: colors.secondaryText, fontSize: 12),
          ),
        ),
        child,
      ],
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context,
    String label,
    IconData icon,
  ) {
    final colors = HotelThemeColors.of(context);
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 19),
      filled: true,
      fillColor: colors.input,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.accent, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error, width: 1.4),
      ),
    );
  }

  Widget _imagePreviews() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final colors = HotelThemeColors.of(context);
        final columns = constraints.maxWidth >= 540
            ? 4
            : constraints.maxWidth >= 360
            ? 3
            : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _images.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) => ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(_images[index], fit: BoxFit.cover),
                Positioned(
                  top: 5,
                  right: 5,
                  child: IconButton.filled(
                    tooltip: 'Remove image ${index + 1}',
                    onPressed: () => setState(() => _images.removeAt(index)),
                    icon: const Icon(Icons.close_rounded, size: 17),
                    style: IconButton.styleFrom(
                      backgroundColor: colors.background.withValues(alpha: .9),
                      foregroundColor: colors.heading,
                      minimumSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label is required.' : null;

  String? _validatePositiveInteger(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number <= 0) {
      return 'This field is required and must be a whole number greater than 0.';
    }
    return null;
  }

  String? _validateAmount(
    String? value, {
    required String label,
    required bool isRequired,
    required bool mustBePositive,
  }) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) {
      return isRequired ? '$label is required.' : null;
    }
    final amount = double.tryParse(input);
    if (amount == null || amount < 0 || (mustBePositive && amount == 0)) {
      return mustBePositive
          ? 'Enter a valid amount greater than 0.'
          : 'Enter a valid amount of 0 or more.';
    }
    return null;
  }

  Future<void> _pickImages() async {
    setState(() => _isPickingImages = true);
    try {
      final selected = await _imagePicker.pickMultiImage(
        imageQuality: 82,
        maxWidth: 1600,
      );
      final previews = await Future.wait(
        selected.map((image) => image.readAsBytes()),
      );
      if (!mounted) return;
      setState(() => _images.addAll(previews));
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ?? 'Unable to select images. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingImages = false);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _roomNumberController.clear();
    _roomNameController.clear();
    _capacityController.clear();
    _priceController.clear();
    _extraGuestChargeController.clear();
    _weekendPriceController.clear();
    _totalRoomsController.clear();
    _descriptionController.clear();
    setState(() {
      _category = null;
      _hasAc = true;
      _isAvailable = true;
      _selectedAmenities.clear();
      _images.clear();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Room saved successfully (UI demo only).'),
        ),
      );
  }
}
