# Graph Report - Boarding-House-Finder  (2026-12-13)

## Corpus Check
- 84 files · ~25,976 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 92 file(s) not represented in the graph (top: (none) 42, .xml 10, .xcconfig 8)
- WARNING: 92 of 218 files seen (42%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 991 nodes · 1435 edges · 63 communities (49 shown, 14 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `4d5f1bc4`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Win32Window
- my_application.cc
- FlutterWindow
- utils.cpp
- pubspec.yaml
- GeneratedPluginRegistrant.swift
- sign_in_screen.dart
- filter_bottom_sheet.dart
- manifest.json
- boarding_house.dart
- win32_window.cpp
- analysis_options.yaml
- MainActivity.kt
- LaunchImage.imageset/README.md
- README.md
- assistant_screen.dart
- app_constants.dart
- listings_view_model.dart
- StatelessWidget
- app_colors.dart
- app_spacing.dart
- auth_view_model.dart
- state_views.dart
- map_home_screen.dart
- student_profile.dart
- gemini_assistant_service.dart
- app_typography.dart
- main_navigation_shell.dart
- map_view_model.dart
- package:boarding_house_finder/core/theme/app_colors.dart
- osm_places_service.dart
- stay_finder_logo.dart
- auth_repository.dart
- app.dart
- favorites_view_model.dart
- explore_screen.dart
- stay_search_bar.dart
- listing_detail_screen.dart
- listing_filter.dart
- package:boarding_house_finder/core/constants/app_constants.dart
- .Create
- favorites_repository.dart
- splash_screen.dart
- onboarding_screen.dart
- windows/flutter/generated_plugin_registrant.cc
- firebase_bootstrap.dart
- .MessageHandler
- Exception
- validators.dart
- profile_repository.dart
- package:boarding_house_finder/features/listings/models/boarding_house.dart
- package:material_ui/material_ui.dart
- package:boarding_house_finder/features/listings/models/boarding_house.dart
- app_text_field.dart
- StatelessWidget
- assistant_view_model.dart
- State
- _LoadingSkeletonCardState

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 27 edges
2. `ListingsViewModel` - 21 edges
3. `AuthViewModel` - 21 edges
4. `FavoritesViewModel` - 19 edges
5. `dependencies` - 15 edges
6. `FlutterWindow` - 12 edges
7. `WindowClassRegistrar` - 8 edges
8. `MapViewModel` - 7 edges
9. `_MyApplication` - 7 edges
10. `AssistantViewModel` - 7 edges

## Surprising Connections (you probably didn't know these)
- `_hydrateDetails` --references--> `ListingsViewModel`  [EXTRACTED]
  lib/features/listings/views/listing_detail_screen.dart → lib/features/listings/view_models/listings_view_model.dart
- `_openRentalInfoSheet` --references--> `ListingsViewModel`  [EXTRACTED]
  lib/features/listings/views/listing_detail_screen.dart → lib/features/listings/view_models/listings_view_model.dart
- `FlutterWindow::OnCreate()` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.cpp → windows/flutter/generated_plugin_registrant.cc
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `build` --references--> `ListingsViewModel`  [EXTRACTED]
  lib/features/listings/views/explore_screen.dart → lib/features/listings/view_models/listings_view_model.dart

## Import Cycles
- None detected.

## Communities (63 total, 14 thin omitted)

### Community 0 - "Win32Window"
Cohesion: 0.17
Nodes (7): FlutterWindow::OnCreate(), Win32Window::Destroy(), Win32Window::OnCreate(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 1 - "my_application.cc"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 2 - "FlutterWindow"
Cohesion: 0.11
Nodes (6): FlutterWindow::OnDestroy(), FlutterWindow, flutter_controller_, FlutterWindow::FlutterWindow(), project_, Win32Window::OnDestroy()

### Community 3 - "utils.cpp"
Cohesion: 0.13
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 4 - "pubspec.yaml"
Cohesion: 0.07
Nodes (29): dependencies, cloud_firestore, cupertino_icons, firebase_auth, firebase_core, flutter, flutter_map, geolocator (+21 more)

### Community 5 - "GeneratedPluginRegistrant.swift"
Cohesion: 0.05
Nodes (19): cloud_firestore, Cocoa, firebase_auth, firebase_core, Flutter, FlutterMacOS, Foundation, geolocator_apple (+11 more)

### Community 6 - "sign_in_screen.dart"
Cohesion: 0.06
Nodes (41): AuthViewModel, build, createState, dispose, _emailController, _ErrorBanner, _formKey, message (+33 more)

### Community 7 - "filter_bottom_sheet.dart"
Cohesion: 0.10
Nodes (21): _amenities, _apply, _availability, build, createState, FilterBottomSheet, _FilterBottomSheetState, _genderPreference (+13 more)

### Community 8 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 9 - "boarding_house.dart"
Cohesion: 0.04
Nodes (41): address, amenities, authorName, authorPhotoUrl, availabilityStatus, BoardingHouseReview, comment, copyWith (+33 more)

### Community 10 - "win32_window.cpp"
Cohesion: 0.13
Nodes (7): Win32Window::GetClientArea(), Win32Window::GetHandle(), Win32Window::Show(), EnableNonClientDpiScaling, WindowClassRegistrar, class_registered_, instance_

### Community 11 - "analysis_options.yaml"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 19 - "assistant_screen.dart"
Cohesion: 0.17
Nodes (12): AssistantViewModel, _AssistantScreenState, build, _ChatBubble, createState, dispose, _inputController, message (+4 more)

### Community 20 - "app_constants.dart"
Cohesion: 0.06
Nodes (30): amenities, AppConstants, appName, availabilityOptions, city, citySearchZoom, currencySymbol, genderPreferences (+22 more)

### Community 21 - "listings_view_model.dart"
Cohesion: 0.06
Nodes (28): _allListings, applyFilter, _autocompleteDebounce, _centerLat, _centerLng, clearSuggestions, dispose, _errorMessage (+20 more)

### Community 22 - "StatelessWidget"
Cohesion: 0.12
Nodes (15): _AvailabilityPill, build, CompactListingPreviewCard, _distanceLine, _FavoriteCircleButton, isFavorite, isSelected, listing (+7 more)

### Community 23 - "app_colors.dart"
Cohesion: 0.07
Nodes (25): accentYellow, accentYellowSoft, AppColors, background, border, disabledText, divider, error (+17 more)

### Community 24 - "app_spacing.dart"
Cohesion: 0.07
Nodes (25): AppSpacing, bottomSheetRadius, buttonRadius, cardRadius, cardShadow, desktopBreakpoint, desktopPadding, floatingShadow (+17 more)

### Community 25 - "auth_view_model.dart"
Cohesion: 0.08
Nodes (19): _authRepository, _authSubscription, clearError, currentUid, dispose, _errorMessage, _friendlyAuthError, isAuthenticated (+11 more)

### Community 26 - "state_views.dart"
Cohesion: 0.10
Nodes (17): actionLabel, build, compact, _controller, createState, dispose, icon, iconFor (+9 more)

### Community 27 - "map_home_screen.dart"
Cohesion: 0.08
Nodes (23): MapViewModel, build, _carouselController, color, count, createState, dispose, icon (+15 more)

### Community 28 - "student_profile.dart"
Cohesion: 0.09
Nodes (19): ChatMessage, id, isError, isUser, text, timestamp, copyWith, createdAt (+11 more)

### Community 29 - "gemini_assistant_service.dart"
Cohesion: 0.12
Nodes (12): apiKey, apiKeyOverride, _buildSystemInstruction, _client, hasApiKey, isOffline, message, model (+4 more)

### Community 30 - "app_typography.dart"
Cohesion: 0.12
Nodes (12): AppTypography, body, bodyMedium, bodySecondary, buttonLabel, caption, captionMedium, display (+4 more)

### Community 31 - "main_navigation_shell.dart"
Cohesion: 0.14
Nodes (11): FavoritesViewModel, FavoritesScreen, build, build, build, createState, initState, _lastLoadedUid (+3 more)

### Community 32 - "map_view_model.dart"
Cohesion: 0.09
Nodes (19): buildClusters, _cachedClusters, _currentZoom, id, isCluster, _lastClusterSource, _lastZoomBucket, latitude (+11 more)

### Community 33 - "package:boarding_house_finder/core/theme/app_colors.dart"
Cohesion: 0.15
Nodes (10): AppTheme, AppTextButton, build, expand, icon, isLoading, label, onPressed (+2 more)

### Community 34 - "osm_places_service.dart"
Cohesion: 0.07
Nodes (23): 40, _buildAddress, _client, description, _extractAmenities, fetchAutocomplete, geocodePhilippinesPlace, _headers (+15 more)

### Community 35 - "stay_finder_logo.dart"
Cohesion: 0.13
Nodes (13): accentColor, build, color, _HousePinPainter, _LogoBadge, onGreenBackground, paint, shouldRepaint (+5 more)

### Community 36 - "auth_repository.dart"
Cohesion: 0.13
Nodes (11): _auth, AuthRepository, authStateChanges, currentUser, fetchOrCreateProfile, _firestore, _requireAuth, sendPasswordResetEmail (+3 more)

### Community 37 - "app.dart"
Cohesion: 0.13
Nodes (9): _AppStage, BoardingHouseFinderApp, build, createState, _markOnboardingSeen, _onboardingSeenKey, _onSplashDone, splashDuration (+1 more)

### Community 38 - "favorites_view_model.dart"
Cohesion: 0.15
Nodes (8): _activeUid, favoriteIds, _favorites, isFavorite, _isLoading, load, _repository, toggleFavorite

### Community 39 - "explore_screen.dart"
Cohesion: 0.19
Nodes (4): onExploreTap, createState, dispose, _searchController

### Community 40 - "stay_search_bar.dart"
Cohesion: 0.13
Nodes (12): activeFilterCount, build, controller, hintText, onChanged, onClear, onFilterTap, onSubmitted (+4 more)

### Community 41 - "listing_detail_screen.dart"
Cohesion: 0.12
Nodes (15): BoardingHouse, _contactOwner, createState, _DetailInfoRow, _hydrateDetails, _hydrating, icon, initState (+7 more)

### Community 42 - "listing_filter.dart"
Cohesion: 0.14
Nodes (13): amenities, availability, copyWith, genderPreference, hasActiveFilters, ListingFilter, matches, maxDistanceKm (+5 more)

### Community 43 - "package:boarding_house_finder/core/constants/app_constants.dart"
Cohesion: 0.22
Nodes (6): AppFormatters, calculateDistanceMeters, formatDate, formatDistance, formatPeso, _toRadians

### Community 44 - ".Create"
Cohesion: 0.15
Nodes (8): Scale(), Point, x, y, Size, height, width, Win32Window::Win32Window()

### Community 45 - "favorites_repository.dart"
Cohesion: 0.20
Nodes (8): addFavorite, FavoritesRepository, _firestore, loadFavorites, _loadLocal, _localKey, removeFavorite, _saveLocal

### Community 46 - "splash_screen.dart"
Cohesion: 0.22
Nodes (5): build, createState, duration, initState, onFinished

### Community 47 - "onboarding_screen.dart"
Cohesion: 0.18
Nodes (8): build, description, _HowItWorksStep, icon, OnboardingScreen, onFindBoardingHouse, onSignIn, title

### Community 49 - "firebase_bootstrap.dart"
Cohesion: 0.20
Nodes (4): _errorMessage, FirebaseBootstrap, initialize, _isReady

### Community 52 - "validators.dart"
Cohesion: 0.25
Nodes (6): AppValidators, confirmPassword, email, _emailRegex, password, requiredField

### Community 53 - "profile_repository.dart"
Cohesion: 0.29
Nodes (4): _firestore, getProfile, ProfileRepository, updateProfile

### Community 54 - "package:boarding_house_finder/features/listings/models/boarding_house.dart"
Cohesion: 0.25
Nodes (5): fetchListings, fetchListingsById, _firestore, FirestoreListingsRepository, saveListing

### Community 57 - "app_text_field.dart"
Cohesion: 0.11
Nodes (15): build, controller, createState, enabled, hintText, initState, keyboardType, label (+7 more)

### Community 58 - "StatelessWidget"
Cohesion: 0.14
Nodes (13): _PriceHistogramBar, _SectionTitle, _BoardingHousePin, _ClusterMarkerBadge, _MapRoundControl, _MapStatusBanner, _PinLegendDot, _ListingPhoto (+5 more)

### Community 59 - "assistant_view_model.dart"
Cohesion: 0.17
Nodes (8): GeminiAssistantService, clearChat, hasApiKey, _isSending, _messages, quickPrompts, sendMessage, _service

### Community 60 - "State"
Cohesion: 0.24
Nodes (9): _StayFinderRootFlow, _StayFinderRootFlowState, AssistantScreen, ExploreScreen, _ExploreScreenState, SplashScreen, _SplashScreenState, AppTextField (+1 more)

## Knowledge Gaps
- **508 isolated node(s):** `AppTypography`, `display`, `heading`, `subheading`, `body` (+503 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 664 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Win32Window` to `FlutterWindow`, `utils.cpp`, `win32_window.cpp`, `.Create`, `.MessageHandler`?**
  _High betweenness centrality (0.060) - this node is a cross-community bridge._
- **What connects `AppTypography`, `display`, `heading` to the rest of the system?**
  _508 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `my_application.cc` be split into smaller, more focused modules?**
  _Cohesion score 0.08735632183908046 - nodes in this community are weakly interconnected._
- **Why does `AuthViewModel` connect `sign_in_screen.dart` to `auth_view_model.dart`, `assistant_screen.dart`, `app.dart`, `main_navigation_shell.dart`?**
  _High betweenness centrality (0.027) - this node is a cross-community bridge._
- **Should `FlutterWindow` be split into smaller, more focused modules?**
  _Cohesion score 0.10526315789473684 - nodes in this community are weakly interconnected._
- **Why does `FlutterWindow` connect `FlutterWindow` to `Win32Window`, `utils.cpp`?**
  _High betweenness centrality (0.018) - this node is a cross-community bridge._
- **Should `utils.cpp` be split into smaller, more focused modules?**
  _Cohesion score 0.12554112554112554 - nodes in this community are weakly interconnected._