# ML Kit text recognition: the plugin references the optional CJK/Devanagari
# recognizer artifacts even when only the Latin model ships. We don't bundle
# those languages, so tell R8 their absence is intentional.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
