import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:verger/ui/helpers/image_picker_helper.dart';
import 'package:verger/ui/theme/const.dart';

class ImageInput extends StatefulWidget {
  const ImageInput({
    super.key,
    required this.label,
    this.onImagePicked,
    required this.imageController,
  });

  final String label;
  final void Function(String? image)? onImagePicked;
  final TextEditingController imageController;

  @override
  State<ImageInput> createState() => _ImageInputState();
}

class _ImageInputState extends State<ImageInput> {
  String? _pickedImage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(widget.label, style: labelStyle),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(8),
                image: _pickedImage != null
                    ? DecorationImage(
                        image: FileImage(File(_pickedImage!)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _pickedImage == null
                  ? Center(
                      child: Icon(
                        Icons.add_photo_alternate_rounded,
                        color: Color(0xFFB3B3B3),
                        size: 54,
                      ),
                    )
                  : null,
            ),
            FilledButton(
              onPressed: () async {
                final selectedImage = await ImagePickerHelper().pickImage(
                  context,
                  ImageSource.gallery,
                );
                if (selectedImage == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Aucune image sélectionnée")),
                  );
                  return;
                }

                setState(() {
                  _pickedImage = selectedImage;
                  widget.imageController.text = selectedImage!;
                });
              },
              style: FilledButton.styleFrom(backgroundColor: orange),
              child: Text("Sélectionner une image"),
            ),
          ],
        ),
      ],
    );
  }
}
