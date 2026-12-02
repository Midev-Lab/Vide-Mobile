# Project structure

```text
lib/
├── main.dart
├── app/                                      # App composition and navigation.
│   ├── app.dart                              # MaterialApp setup.
│   ├── router.dart                           # Route-to-screen mappings.
│   ├── routes.dart                           # Route paths and names.
│   └── widgets/                              # Application shell and navigation UI.
│       ├── app_shell.dart
│       ├── app_sidebar.dart
│       ├── dashboard.dart
│       └── dashboard_header.dart
├── core/                                     # Infrastructure shared across features.
│   ├── config/                               # Existing app configuration.
│   │   └── app_config.dart
│   ├── network/                              # API client and network interceptors.
│   │   ├── auth_interceptor.dart
│   │   ├── dio_client.dart
│   │   ├── network.dart
│   │   └── token_manager.dart
│   ├── storage/                              # Local and secure storage.
│   │   ├── app_storage.dart
│   │   └── storage.dart
│   └── theme/                                # Theme, colors, typography, and tokens.
│       ├── app_colors.dart
│       ├── app_icons.dart
│       ├── app_motion.dart
│       ├── app_radii.dart
│       ├── app_shadows.dart
│       ├── app_spacing.dart
│       ├── app_text_styles.dart
│       ├── app_theme.dart
│       ├── theme.dart
│       └── theme_provider.dart
├── features/                                 # Feature-owned screens and implementation.
│   ├── blank/
│   │   └── screens/                          # Blank screen.
│   │       └── blank_screen.dart
│   ├── chat/
│   │   ├── data/                             # Chat models, repositories, and services.
│   │   │   ├── models/
│   │   │   │   ├── attach_action.dart
│   │   │   │   └── chat_quota.dart
│   │   │   ├── repositories/
│   │   │   │   └── chat_quota_repository.dart
│   │   │   └── services/
│   │   │       ├── attach_picker_service.dart
│   │   │       ├── camera_permission_gateway.dart
│   │   │       ├── camera_preview_controller.dart
│   │   │       └── recent_photos_service.dart
│   │   ├── screens/                          # Chat, chat list, attachment, and scanner screens.
│   │   │   ├── all_chats_screen.dart
│   │   │   ├── attach_menu_screen.dart
│   │   │   ├── chat_home_screen.dart
│   │   │   ├── chat_screen.dart
│   │   │   ├── scanner_screen.dart
│   │   │   └── sidebar_active_chat_screen.dart
│   │   ├── state/                            # Chat and attachment state.
│   │   │   ├── attach_sheet_controller.dart
│   │   │   └── chat_quota_providers.dart
│   │   └── widgets/                          # Widgets used only by chat.
│   │       ├── add_chat_card.dart
│   │       ├── attach_menu.dart
│   │       ├── attach_sheet.dart
│   │       ├── chat_code_block.dart
│   │       ├── chat_composer.dart
│   │       ├── chat_empty_state.dart
│   │       ├── recent_photos_strip.dart
│   │       ├── scan_tile.dart
│   │       └── utility_tile.dart
│   ├── debug/
│   │   └── screens/                          # Debug-only screen gallery.
│   │       └── debug_screen_gallery_screen.dart
│   ├── flashcards/
│   │   └── screens/                          # Flashcards screens.
│   │       └── flashcards_screen.dart
│   ├── focus/
│   │   ├── screens/                           # Focus timer and popover screens.
│   │   │   ├── focus_session_popover_screen.dart
│   │   │   └── focus_timer_screen.dart
│   │   ├── state/                             # Focus timer controller.
│   │   │   └── focus_timer_controller.dart
│   │   └── widgets/                           # Focus-specific controls and popovers.
│   │       ├── focus_timer_header_control.dart
│   │       └── focus_timer_popover.dart
│   ├── navigation/
│   │   └── screens/                          # App drawer screen.
│   │       └── app_drawer_screen.dart
│   ├── profile/
│   │   └── screens/                          # Study profile screens.
│   │       ├── study_profile_edit_screen.dart
│   │       └── study_profile_screen.dart
│   └── study_mode/
│       ├── screens/                          # Study mode screen.
│       │   └── study_mode_sheet_screen.dart
│       └── widgets/                          # Study mode selection sheet and model.
│           └── study_mode_sheet.dart
└── shared/
    └── widgets/                              # Reusable widgets used across features.
        ├── app_button.dart
        ├── app_draggable_sheet.dart
        ├── app_icon.dart
        ├── app_pressable.dart
        ├── app_text_field.dart
        ├── bottom_sheet_helper.dart
        └── widgets.dart
```

`AppIcon` is rendered from `shared/widgets/app_icon.dart`; the icon registry remains in `core/theme/app_icons.dart`.

## Where do I put a new screen?

Create it under `lib/features/<feature>/screens/<screen>_screen.dart`. Add its path/name
constant in `lib/app/routes.dart`, then register the screen in `lib/app/router.dart`.
Navigate to it using an `AppRoutes` constant.
