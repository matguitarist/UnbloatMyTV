package io.github.matguitarist.unbloatmytv

import android.app.Application
import android.content.Context
import java.io.File
import java.util.Locale

class UnbloatApp : Application() {
    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(Language.wrap(base))
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    companion object {
        lateinit var instance: UnbloatApp
            private set

        /** The active activity's context, so str() and LocText follow the chosen in-app language on every Android version. */
        @Volatile
        var localizedContext: Context? = null

        /** Backups, the catalog cache and the ADB key, inside the app's private storage. */
        val dataDir: File get() = instance.filesDir
    }
}

/** UI text from strings.xml, for code outside Compose. Placeholders are %1$s, so everything goes in as text. */
fun str(id: Int, vararg args: Any): String {
    val ctx = UnbloatApp.localizedContext ?: UnbloatApp.instance
    return if (args.isEmpty()) ctx.getString(id)
    else ctx.getString(id, *args.map { it.toString() }.toTypedArray())
}

/** Catalog text comes in English and French; the app's language picks one. */
data class LocText(val en: String, val fr: String) {
    val text: String get() = if (isFrench) fr.ifEmpty { en } else en
    override fun toString() = text

    companion object {
        val isFrench: Boolean
            get() {
                val ctx = UnbloatApp.localizedContext ?: UnbloatApp.instance
                val locale = ctx.resources.configuration.locales.let { if (it.isEmpty) Locale.getDefault() else it[0] }
                return locale.language == "fr"
            }
    }
}
