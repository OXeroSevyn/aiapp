# MediaPipe & LiteRT ProGuard Rules
-keep class com.google.mediapipe.** { *; }
-dontwarn com.google.mediapipe.**
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.protobuf.**

# Specific LLM Inference Rules
-keep class com.google.mediapipe.tasks.genai.** { *; }
-keep class com.google.mediapipe.framework.** { *; }
-keep interface com.google.mediapipe.framework.** { *; }

# Flutter Gemma specific keep
-keep class com.google.mediapipe.proto.** { *; }
-keep class com.google.mediapipe.tasks.components.containers.** { *; }
