package com.mobilenext.Milliways.model

import android.os.Handler
import android.os.Looper
import java.io.IOException
import java.util.concurrent.TimeUnit
import okhttp3.Call
import okhttp3.Callback
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import org.json.JSONException
import org.json.JSONObject

data class Coupon(val name: String, val percentOff: Int, val centsOff: Int) {
    // The percentage comes off first, then the fixed amount
    fun discountInCents(totalInCents: Long): Long = (totalInCents * percentOff + 50) / 100 + centsOff
}

sealed interface CouponResult {
    data class Found(val coupon: Coupon) : CouponResult
    data object Unknown : CouponResult
    data object Failed : CouponResult
}

object CouponService {
    private const val BASE_URL = "https://mobilewright.dev/samples/milliways/coupons/"
    private const val TIMEOUT_SECONDS = 30L
    private val CODE = Regex("[A-Za-z0-9]{1,20}")

    private val client by lazy {
        OkHttpClient.Builder().callTimeout(TIMEOUT_SECONDS, TimeUnit.SECONDS).build()
    }
    private val mainThread by lazy { Handler(Looper.getMainLooper()) }

    // null unless the code is plain ASCII letters and digits, so nothing else ever reaches the URL.
    // Checked before uppercasing, which turns some other letters into ASCII ones (ß becomes SS).
    fun urlFor(code: String): String? {
        if (!CODE.matches(code)) {
            return null
        }
        return BASE_URL + code.uppercase() + ".json"
    }

    // onResult runs on the main thread
    fun fetch(url: String, onResult: (CouponResult) -> Unit): Call {
        val call = client.newCall(Request.Builder().url(url).build())
        call.enqueue(object : Callback {
            override fun onFailure(call: Call, e: IOException) = deliver(CouponResult.Failed)

            override fun onResponse(call: Call, response: Response) {
                val result = try {
                    response.use { parse(it.code, it.body?.string().orEmpty()) }
                } catch (e: IOException) {
                    CouponResult.Failed
                }
                deliver(result)
            }

            private fun deliver(result: CouponResult) {
                mainThread.post { onResult(result) }
            }
        })
        return call
    }

    fun parse(status: Int, body: String): CouponResult {
        if (status == 404) {
            return CouponResult.Unknown
        }
        if (status != 200) {
            return CouponResult.Failed
        }
        return try {
            val json = JSONObject(body)
            // getInt and getString would convert other types, such as 1.5 to 1
            val name = json.get("name") as? String
            val percentOff = json.get("percentOff") as? Int
            val centsOff = json.get("centsOff") as? Int
            if (name == null || percentOff == null || percentOff !in 0..100 || centsOff == null || centsOff < 0) {
                CouponResult.Failed
            } else {
                CouponResult.Found(Coupon(name, percentOff, centsOff))
            }
        } catch (e: JSONException) {
            CouponResult.Failed
        }
    }
}
