import 'package:image_picker/image_picker.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';

class ProfileInfoCard extends StatefulWidget {
  final enUserType userType;
  final String? name;
  final String? department;
  final String? photoUrl;
  final ImageProvider<Object>? photoImage;
  final Future<void> Function(XFile)? onPhotoChanged;
  final String? bio;
  final String? officeLocation;
  final Future<void> Function(String)? onBioChanged;
  final Future<void> Function(String)? onOfficeLocationChanged;
  final enEducationalLevel? educationLevel;

  const ProfileInfoCard({
    super.key,
    required this.userType,
    this.name,
    this.department,
    this.photoUrl,
    this.photoImage,
    this.onPhotoChanged,
    this.bio,
    this.officeLocation,
    this.onBioChanged,
    this.onOfficeLocationChanged,
    this.educationLevel,
  });

  @override
  State<ProfileInfoCard> createState() => _ProfileInfoCardState();
}

class _ProfileInfoCardState extends State<ProfileInfoCard> {
  bool _isSaving = false;

  String _initials(String name) {
    final cleaned = name
        .replaceFirst(RegExp(r'^\s*Dr\.?\s+', caseSensitive: false), '')
        .trim();
    if (cleaned.isEmpty) return "";
    final parts = cleaned.split(RegExp(r'\s+'));
    return parts.length == 1
        ? parts.first[0].toUpperCase()
        : "${parts.first[0]}${parts.last[0]}".toUpperCase();
  }

  Future<void> _changePhoto() async {
    final callback = widget.onPhotoChanged;
    if (_isSaving || callback == null) return;

    setState(() => _isSaving = true);
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (!mounted || photo == null) return;

      final bytes = await photo.readAsBytes();
      if (!mounted) return;

      // Make sure Flutter can display the selected image.
      final decoded = await decodeImageFromList(bytes);
      decoded.dispose();
      if (!mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);
          final color = theme.colorScheme;
          return AlertDialog(
            backgroundColor: color.surfaceContainer,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            scrollable: true,
            title: Text(
              "Change profile photo",
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Center(
              child: CircleAvatar(
                radius: 64,
                backgroundColor: color.primaryContainer,
                foregroundImage: MemoryImage(bytes),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(100, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text("Save"),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;
      await callback(photo);
      if (mounted) {
        AppSnackBar.success(context, "Profile photo updated.");
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(
          context,
          "Could not update profile photo. Try again.",
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _editText({
    required String title,
    required String initialValue,
    required String hint,
    required bool isBio,
    required Future<void> Function(String)? callback,
  }) async {
    if (_isSaving || callback == null) return;

    final value = await showDialog<String>(
      context: context,
      builder: (_) => _ProfileTextDialog(
        title: title,
        initialValue: initialValue,
        hint: hint,
        isBio: isBio,
      ),
    );

    if (!mounted || value == null || value == initialValue) return;

    setState(() => _isSaving = true);
    try {
      await callback(value);
      if (mounted) {
        AppSnackBar.success(
          context,
          isBio ? "Bio updated." : "Office location updated.",
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(
          context,
          isBio
              ? "Could not update bio. Try again."
              : "Could not update office location. Try again.",
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final name = widget.name?.trim() ?? "";
    final department = widget.department?.trim() ?? "";
    final officeLocation = widget.officeLocation?.trim() ?? "";
    final bio = widget.bio?.trim() ?? "";
    final photoUrl = widget.photoUrl?.trim() ?? "";
    final ImageProvider<Object>? avatarImage =
        widget.photoImage ?? (photoUrl.isEmpty ? null : NetworkImage(photoUrl));
    final canEditPhoto = !_isSaving && widget.onPhotoChanged != null;
    final isProfessor = widget.userType == enUserType.professor;
    final role = switch (widget.userType) {
      enUserType.professor => "Professor",
      enUserType.student => "Student",
      enUserType.guest => "Guest",
    };
    final canEditBio = !_isSaving && widget.onBioChanged != null;
    final canEditLocation =
        !_isSaving && widget.onOfficeLocationChanged != null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: color.surfaceContainer,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Tooltip(
                  message: widget.onPhotoChanged == null
                      ? "Photo editing unavailable"
                      : "Change profile photo",
                  child: Semantics(
                    button: true,
                    enabled: canEditPhoto,
                    child: InkWell(
                      onTap: canEditPhoto ? _changePhoto : null,
                      borderRadius: BorderRadius.circular(32),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: color.primaryContainer,
                            foregroundColor: color.onPrimaryContainer,
                            foregroundImage: avatarImage,
                            onForegroundImageError: avatarImage == null
                                ? null
                                : (_, _) {},
                            child: name.isEmpty
                                ? const Icon(Icons.person_outline, size: 28)
                                : Text(
                                    _initials(name),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18,
                                    ),
                                  ),
                          ),
                          Positioned(
                            right: -3,
                            bottom: -2,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: canEditPhoto
                                    ? color.primary
                                    : color.surfaceContainerHighest,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: color.surfaceContainer,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.camera_alt_outlined,
                                size: 13,
                                color: canEditPhoto
                                    ? color.onPrimary
                                    : color.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? "Profile details unavailable" : name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: color.onSurface,
                        ),
                      ),
                      if (department.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(department, style: theme.textTheme.bodySmall),
                      ],
                      const SizedBox(height: 3),
                      Text(role, style: theme.textTheme.bodySmall),

                      if (widget.userType != enUserType.guest &&
                          widget.educationLevel != null &&
                          widget.educationLevel !=
                              enEducationalLevel.Professor) ...[
                        const SizedBox(height: 3),
                        Text(
                          widget.educationLevel!.name,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: "Edit bio",
                  onPressed: canEditBio
                      ? () => _editText(
                          title: "Edit bio",
                          initialValue: bio,
                          hint: "Write a short bio",
                          isBio: true,
                          callback: widget.onBioChanged,
                        )
                      : null,
                  icon: const Icon(Icons.edit_outlined, size: 21),
                  color: color.primary,
                ),
              ],
            ),
            if (bio.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                bio,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
              ),
            ],
            if (isProfessor) ...[
              const SizedBox(height: 10),
              Divider(color: color.primaryContainer),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: color.onPrimaryContainer,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          officeLocation.isEmpty
                              ? "Not available"
                              : officeLocation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: "Edit office location",
                    onPressed: canEditLocation
                        ? () => _editText(
                            title: "Edit office location",
                            initialValue: officeLocation,
                            hint: "e.g. Office B-214",
                            isBio: false,
                            callback: widget.onOfficeLocationChanged,
                          )
                        : null,
                    icon: const Icon(Icons.edit_outlined, size: 21),
                    color: color.primary,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileTextDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String hint;
  final bool isBio;

  const _ProfileTextDialog({
    required this.title,
    required this.initialValue,
    required this.hint,
    required this.isBio,
  });

  @override
  State<_ProfileTextDialog> createState() => _ProfileTextDialogState();
}

class _ProfileTextDialogState extends State<_ProfileTextDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _value = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return AlertDialog(
      backgroundColor: color.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      scrollable: true,
      title: Text(
        widget.title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          initialValue: _value,
          maxLines: widget.isBio ? 4 : 1,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: Icon(
              widget.isBio ? Icons.edit_note : Icons.location_on_outlined,
            ),
          ),
          onChanged: (value) => _value = value,
          validator: (value) {
            if (!widget.isBio && (value == null || value.trim().isEmpty)) {
              return "Office location is required";
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(100, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, _value.trim());
            }
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}
