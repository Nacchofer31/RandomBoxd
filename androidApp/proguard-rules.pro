# R8 rules for RandomBoxd (composeApp)
#
# The default proguard-android-optimize.txt handles Android components,
# Parcelable, enums and kotlinx-coroutines via bundled consumer rules.
# Room 2.7.2, kotlinx-serialization 1.9.0 and kotlin-reflect ship their own
# consumer rules. Koin 4.x resolves definitions by direct class reference
# (::singleOf/viewModelOf/koinViewModel<T>()), which R8 retains automatically,
# so no blanket rules are needed for it.
#
# Compose Multiplatform resources are accessed statically (Res.string.xxx) and
# resolved by asset path at runtime, so R8 retains the referenced members.

# ---------------------------------------------------------------------------
# Type-safe navigation: enums used as route arguments
# ---------------------------------------------------------------------------
# androidx.navigation turns a route argument's SerialDescriptor into a NavType by
# reflectively resolving the descriptor serialName with Class.forName(...)
# (androidx/navigation/serialization/NavTypeConverter.android.kt -> SerialDescriptor.getClass(),
# used by parseEnum/parseNullableEnum/parseEnumList).
#
# kotlinx-serialization's bundled consumer rules explicitly ALLOW obfuscation of
# @Serializable classes (META-INF/com.android.tools/r8/kotlinx-serialization-r8.pro:
# -keep, allowshrinking, allowoptimization, allowobfuscation ...), while the serialName
# baked into the generated descriptor stays the compile-time FQ name. In a minified build the
# class was therefore renamed, Class.forName(FQ name) failed and every launch of the
# tournament route (and every back-stack restore) crashed with:
#   IllegalArgumentException: Cannot find class with name
#   "com.nacchofer31.randomboxd.tournament.domain.model.TournamentSize".
#   ... If the build is minified, try annotating the Enum class with "androidx.annotation.Keep"
#
# -keep (unlike -keepclassmembers / -keepnames) keeps the class itself, its exact name AND its
# members: Navigation reads the enum constants and kotlinx-serialization needs <clinit> to
# populate them.

# Route argument: RandomBoxdRoute.Tournament(size = TournamentSize).
-keep class com.nacchofer31.randomboxd.tournament.domain.model.TournamentSize { *; }

# Companion @Serializable enum of the same domain model (Tournament/TournamentState payloads).
# Not a route argument today, but it is a serialName-resolved enum in the same feature and would
# fail the exact same way if it ever appears in a route or saved state, so keep the pair together.
-keep class com.nacchofer31.randomboxd.tournament.domain.model.TournamentRoundName { *; }

