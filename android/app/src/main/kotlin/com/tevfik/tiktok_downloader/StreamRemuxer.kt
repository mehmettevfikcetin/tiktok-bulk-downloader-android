package com.tevfik.tiktok_downloader

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import java.io.File
import java.io.IOException
import java.nio.ByteBuffer
import kotlin.math.abs

/**
 * Puts the picture and sound of an MPEG-TS file, which is what many sites stream,
 * into an MP4 file. Nothing is converted, so it takes seconds. The FFmpeg of the
 * app is a small one that cannot read MPEG-TS.
 */
object StreamRemuxer {
    private const val BUFFER_SIZE = 4 * 1024 * 1024

    // More than pictures are ever out of order, and less than any piece lasts.
    private const val JUMP_US = 1_000_000L
    private const val PAUSE_US = 30_000L

    /**
     * Returns how many seconds the file has. Throws when [source] has nothing that
     * an MP4 file can hold.
     */
    fun toMp4(source: String, target: String): Double {
        val extractor = MediaExtractor()
        var muxer: MediaMuxer? = null
        try {
            extractor.setDataSource(source)
            muxer = MediaMuxer(target, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
            // The first picture and the first sound; others are translations.
            val tracks = HashMap<Int, Int>()
            for (kind in listOf("video/", "audio/")) {
                val track = (0 until extractor.trackCount).firstOrNull {
                    mimeOf(extractor.getTrackFormat(it)).startsWith(kind)
                } ?: continue
                extractor.selectTrack(track)
                tracks[track] = muxer.addTrack(extractor.getTrackFormat(track))
            }
            if (tracks.isEmpty()) throw IOException("The stream has neither picture nor sound")
            muxer.start()
            val end = copy(extractor, muxer, tracks)
            muxer.stop()
            return end / 1e6
        } catch (t: Throwable) {
            File(target).delete()
            throw IOException("The stream could not be converted: ${t.message ?: t}", t)
        } finally {
            extractor.release()
            try {
                muxer?.release()
            } catch (_: IllegalStateException) {
                // It was not started, or has failed already.
            }
        }
    }

    /** Returns when the last sample is, in microseconds. */
    private fun copy(extractor: MediaExtractor, muxer: MediaMuxer, tracks: Map<Int, Int>): Long {
        val buffer = ByteBuffer.allocateDirect(BUFFER_SIZE)
        val sample = MediaCodec.BufferInfo()
        // The clock of a stream may begin at any time, and begin anew where something
        // was put in, such as an advert. A file has one clock that begins at 0: this
        // is what to add to the time of each part of the stream.
        val shifts = mutableListOf(-extractor.sampleTime.coerceAtLeast(0))
        val partOf = HashMap<Int, Int>()
        val lastOf = HashMap<Int, Long>()
        val sound = tracks.keys.firstOrNull {
            mimeOf(extractor.getTrackFormat(it)).startsWith("audio/")
        }
        var end = 0L
        while (true) {
            val size = extractor.readSampleData(buffer, 0)
            if (size < 0) return end
            val track = extractor.sampleTrackIndex
            val last = lastOf[track]
            var part = partOf[track] ?: 0
            var time = extractor.sampleTime + shifts[part]
            // Where only one of the two pauses, it goes on at the time of the other.
            if (last != null && abs(time - last) > JUMP_US && abs(time - end) > JUMP_US) {
                part++
                // Picture and sound of a part stay together.
                if (part == shifts.size) shifts.add(end + PAUSE_US - extractor.sampleTime)
                partOf[track] = part
                time = extractor.sampleTime + shifts[part]
            }
            // Unlike pictures, sound is refused when it is out of order.
            if (last != null && track == sound) time = maxOf(time, last + 1)
            val isKey = extractor.sampleFlags and MediaExtractor.SAMPLE_FLAG_SYNC != 0
            sample.set(
                0,
                size,
                time.coerceAtLeast(0),
                if (isKey) MediaCodec.BUFFER_FLAG_KEY_FRAME else 0
            )
            muxer.writeSampleData(tracks.getValue(track), buffer, sample)
            lastOf[track] = time
            end = maxOf(end, time)
            extractor.advance()
        }
    }

    private fun mimeOf(format: MediaFormat) = format.getString(MediaFormat.KEY_MIME).orEmpty()
}
