package com.hmh.multi_store_push_update

import android.os.Handler
import android.os.Looper
import java.util.concurrent.atomic.AtomicBoolean

/** Completes a Pigeon callback exactly once, hopping to the main thread when one exists. */
internal class OnceCallback<T>(
    private val callback: (Result<T>) -> Unit,
    private val mainHandler: Handler? = mainHandlerOrNull(),
    private val onComplete: () -> Unit = {},
) {
    private val completed = AtomicBoolean(false)

    fun success(value: T) {
        complete(Result.success(value))
    }

    fun failure(error: Throwable) {
        complete(Result.failure(error))
    }

    fun complete(result: Result<T>) {
        if (!completed.compareAndSet(false, true)) {
            return
        }
        onComplete()
        val handler = mainHandler
        if (handler == null || Looper.myLooper() == handler.looper) {
            callback(result)
        } else {
            handler.post { callback(result) }
        }
    }

    val isCompleted: Boolean
        get() = completed.get()

    private companion object {
        fun mainHandlerOrNull(): Handler? {
            return try {
                val looper = Looper.getMainLooper() ?: return null
                Handler(looper)
            } catch (_: Exception) {
                null
            }
        }
    }
}
