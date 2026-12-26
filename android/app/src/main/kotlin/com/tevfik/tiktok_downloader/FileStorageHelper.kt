package com.tevfik.tiktok_downloader

import android.Manifest
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import android.webkit.MimeTypeMap
import androidx.annotation.RequiresApi
import java.io.File
import java.io.FileInputStream
import java.io.IOException

object FileStorageHelper {
    private const val TAG = "FileStorageHelper"
    private const val SUBDIR = "TikTok Downloader"
    private val MUSIC_ONLY = Regex("\\.(m4a|mp3)\\b")

    /** Within the shared storage of the device. */
    val FOLDER = "${Environment.DIRECTORY_DOWNLOADS}/$SUBDIR"

    /** Before Android 10 the app needs a permission to save anything. */
    fun canSave(context: Context): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ||
            context.checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) ==
            PackageManager.PERMISSION_GRANTED

    /** The same folder as a file, which is all there is before Android 10. */
    @Suppress("DEPRECATION")
    private fun folder() = File(Environment.getExternalStorageDirectory(), FOLDER)

    /**
     * Copies [cacheFile] into the public Downloads folder. Throws when the file
     * could not be saved, so the caller never mistakes a lost video for a saved
     * one; a half-written entry is removed first.
     */
    @JvmStatic
    fun copyFromCacheToMediaStore(
        context: Context,
        cacheFile: File,
        displayName: String
    ): Uri {
        if (!cacheFile.exists()) {
            throw IOException("Cache file missing: ${cacheFile.name}")
        }

        val safeName = sanitizeFilename(displayName)
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            saveToMediaStore(context, cacheFile, safeName)
        } else {
            saveToFolder(context, cacheFile, safeName)
        }
    }

    private fun saveToFolder(context: Context, cacheFile: File, name: String): Uri {
        val folder = folder()
        if (!folder.isDirectory && !folder.mkdirs()) {
            throw IOException("The folder ${folder.path} could not be created")
        }
        var target = File(folder, name)
        var copy = 0
        while (!target.createNewFile()) {
            copy++
            target = File(
                folder,
                name.substringBeforeLast('.') + " ($copy)." + name.substringAfterLast('.')
            )
        }
        try {
            cacheFile.copyTo(target, overwrite = true)
        } catch (t: Throwable) {
            Log.e(TAG, "copy failed", t)
            target.delete()
            throw t
        }
        // Galleries only show what Android has been told about.
        MediaScannerConnection.scanFile(context, arrayOf(target.path), null, null)
        return Uri.fromFile(target)
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun saveToMediaStore(context: Context, cacheFile: File, name: String): Uri {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeTypeOf(name))
            put(MediaStore.MediaColumns.RELATIVE_PATH, "$FOLDER/")
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }

        val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("MediaStore did not create the file")

        try {
            val output = resolver.openOutputStream(uri, "w")
                ?: throw IOException("MediaStore did not open the file")
            output.use { out ->
                FileInputStream(cacheFile).use { input ->
                    input.copyTo(out, bufferSize = 64 * 1024)
                }
            }
            // A file left pending stays hidden and Android deletes it after a
            // week, so this step is part of saving.
            val finalize = ContentValues().apply {
                put(MediaStore.MediaColumns.IS_PENDING, 0)
            }
            if (resolver.update(uri, finalize, null, null) == 0) {
                throw IOException("MediaStore did not publish the file")
            }
        } catch (t: Throwable) {
            Log.e(TAG, "copy failed", t)
            try {
                resolver.delete(uri, null, null)
            } catch (_: Throwable) {
            }
            throw t
        }
        return uri
    }

    /**
     * The ids of the files in the folder: what follows the last underscore of
     * their names. See video_id in sites.py.
     */
    @JvmStatic
    fun listExistingDownloadedIds(context: Context): Set<String> {
        val ids = HashSet<String>()
        try {
            for (name in savedNames(context)) {
                // The id is between the LAST underscore and the extension.
                val id = name.substringBeforeLast(".").substringAfterLast("_", "")
                // Further copies of a file get " (1)", " (2)", ... added; strip
                // it so all copies map to the base id.
                val cleanId = id.replace(Regex("""\s*\(\d+\)$"""), "").trim()
                // Older versions saved only the music of a photo post on TikTok,
                // whose ids are numbers. That does not count: its pictures are
                // still to be downloaded.
                if (MUSIC_ONLY.containsMatchIn(name) && cleanId.all(Char::isDigit)) continue
                if (cleanId.isNotBlank()) ids.add(cleanId)
            }
        } catch (t: Throwable) {
            Log.w(TAG, "listExistingDownloadedIds failed", t)
        }
        Log.i(TAG, "listExistingDownloadedIds: ${ids.size}")
        return ids
    }

    private fun savedNames(context: Context): List<String> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return folder().list().orEmpty().toList()
        }
        val names = ArrayList<String>()
        context.contentResolver.query(
            MediaStore.Downloads.EXTERNAL_CONTENT_URI,
            arrayOf(MediaStore.MediaColumns.DISPLAY_NAME),
            MediaStore.MediaColumns.RELATIVE_PATH + " LIKE ?",
            arrayOf("$FOLDER/%"),
            null
        )?.use { cursor ->
            while (cursor.moveToNext()) cursor.getString(0)?.let { names.add(it) }
        }
        return names
    }

    /**
     * The saved file of a post, or the first of its pictures; null if it is gone.
     * Of a video that was saved in several qualities it is the last one.
     */
    fun findSaved(context: Context, id: String): Uri? {
        if (id.isEmpty()) return null
        // MediaStore is asked on every Android: other apps cannot open a plain
        // file:// address.
        val isModern = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q
        val files = if (isModern) {
            MediaStore.Downloads.EXTERNAL_CONTENT_URI
        } else {
            MediaStore.Files.getContentUri("external")
        }
        @Suppress("DEPRECATION")
        val path = if (isModern) {
            MediaStore.MediaColumns.RELATIVE_PATH + " || " + MediaStore.MediaColumns.DISPLAY_NAME
        } else {
            MediaStore.MediaColumns.DATA
        }
        return try {
            context.contentResolver.query(
                files,
                arrayOf(MediaStore.MediaColumns._ID, MediaStore.MediaColumns.MIME_TYPE),
                "$path LIKE ? ESCAPE '!'",
                arrayOf("%$FOLDER/%!_$id%"),
                MediaStore.MediaColumns._ID
            )?.use {
                if (!it.moveToFirst()) return null
                if (it.getString(1)?.startsWith("video/") == true) it.moveToLast()
                ContentUris.withAppendedId(files, it.getLong(0))
            }
        } catch (t: Throwable) {
            Log.w(TAG, "findSaved failed", t)
            null
        }
    }

    /**
     * Python-friendly bridge. Used as `storage_helper` in [downloader.process_queue].
     * Returns the inserted URI as String; throws when the file was not saved.
     */
    class PythonBridge(private val context: Context) {
        fun copy_to_media_store(cachePath: String, displayName: String): String =
            copyFromCacheToMediaStore(context, File(cachePath), displayName).toString()

        fun list_existing_ids(): List<String> {
            return listExistingDownloadedIds(context).toList()
        }

        fun remux_ts(source: String, target: String): Double = StreamRemuxer.toMp4(source, target)
    }

    private fun mimeTypeOf(name: String): String =
        MimeTypeMap.getSingleton()
            .getMimeTypeFromExtension(name.substringAfterLast('.', "").lowercase())
            ?: "video/mp4"

    private fun sanitizeFilename(name: String): String {
        // MediaStore is strict about path separators; collapse any to underscore.
        val cleaned = name.replace(Regex("[\\\\/]+"), "_").trim()
        return if (cleaned.isEmpty()) "video.mp4" else cleaned
    }
}
