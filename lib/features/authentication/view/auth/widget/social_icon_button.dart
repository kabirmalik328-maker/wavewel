import 'package:flutter/material.dart';

class SocialIconButton extends StatelessWidget {
  final  icon;
  
  final VoidCallback? onTap;

  const SocialIconButton({
    super.key,
     this.icon,
    
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        
        ),
        child: icon
      ),
    );
  }
}