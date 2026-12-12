package com.bitwarden.data.repository.util

import com.bitwarden.data.datasource.disk.model.EnvironmentUrlDataJson
import com.bitwarden.data.repository.model.Environment

/**
 * Converts a raw [EnvironmentUrlDataJson] to an externally-consumable [Environment].
 */
fun EnvironmentUrlDataJson.toEnvironmentUrls(): Environment =
    when (this) {
        EnvironmentUrlDataJson.DEFAULT_US,
        EnvironmentUrlDataJson.DEFAULT_LEGACY_US,
            -> Environment.Prod.Us

        EnvironmentUrlDataJson.DEFAULT_EU,
        EnvironmentUrlDataJson.DEFAULT_LEGACY_EU,
            -> Environment.Prod.Eu

        EnvironmentUrlDataJson.DEFAULT_FED_RAMP -> Environment.Prod.FedRamp
        else -> Environment.SelfHosted(environmentUrlData = this)
    }

/**
 * The family's own server, used until the user picks another one on the login screen.
 */
private val FAMILY_SERVER: EnvironmentUrlDataJson =
    EnvironmentUrlDataJson(base = "https://home-cloud.tailb8bfd5.ts.net:10000")

/**
 * Converts a nullable [EnvironmentUrlDataJson] to an [Environment], where `null` values default to
 * the family server.
 */
fun EnvironmentUrlDataJson?.toEnvironmentUrlsOrDefault(): Environment =
    (this ?: FAMILY_SERVER).toEnvironmentUrls()
