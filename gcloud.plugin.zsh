# -*- mode: sh; eval: (sh-set-shell "zsh") -*-
#
# @name gcloud
# @brief Set up Google Cloud SDK environment
# @repository https://github.com/johnstonskj/zsh-gcloud-plugin
# @version 0.1.0
# @license MIT AND Apache-2.0
#
# @description
#
# set the `GCLOUD_SDK_HOME` environment variable if the `gcloud-cli` formula is
# installed, then add to `PATH`, and add completions.
#
# ### Public Variables
#
# * **GCLOUD_SDK_HOME**: The root directory for the SDK installation.
#

zplugins_declare_plugin_dependencies gcloud brew shlog

typeset -gi EC_SUCCESS
typeset -gi EC_NOT_FOUND_ERROR
typeset -gi EC_NOT_INSTALLED_ERROR

typeset -g GCLOUD_SDK_HOME

#
# @description
#
# Set the environment for the Google Cloud SDK and CLI.
#
# @noargs
#
# @exitcode 0 Success.
# @exitcode 1 Directory or file not found in cask.
# @exitcode 2 Cask not installed in Homebrew.
#
# @set GCLOUD_SDK_HOME path The root directory for the SDK installation.
#
gcloud_plugin_init() {
    builtin emulate -L zsh
    builtin setopt extended_glob warn_create_global typeset_silent no_short_loops rc_quotes no_auto_pushd

    # Save and export any additional environment variables here.
    zplugins_envvar_save gcloud GCLOUD_SDK_HOME

    local cask_path="$(homebrew_cask_prefix gcloud-cli)"

    if [[ -n "${cask_path}" ]]; then
        GCLOUD_SDK_HOME="${cask_path}/latest/google-cloud-sdk"

        if [[ -d "${GCLOUD_SDK_HOME}/bin" ]]; then
            zplugins_add_to_path gcloud "${GCLOUD_SDK_HOME}/bin"
        else
            log_error "zsh-gcloud: no 'bin' directory found in gcloud-cli cask."
            return ${EC_NOT_FOUND_ERROR}
        fi

        if [[ -f "${GCLOUD_SDK_HOME}/completion.zsh.inc" ]]; then
            source "${GCLOUD_SDK_HOME}/completion.zsh.inc"
        else
            log_warning "zsh-gcloud: no 'completion.zsh.inc' found found in gcloud-cli cask."
        fi
        return ${EC_SUCCESS}
    else
        log_error "zsh-gcloud: the Homebrew cask 'gcloud-cli' does not seem to be installed."
        return ${EC_NOT_INSTALLED_ERROR}
    fi
}

#
# @description
#
# Called when the plugin is unloaded to clean up after itself.
#
# @noargs
#
# @set GCLOUD_SDK_HOME path The root directory for the SDK installation.
#
gcloud_plugin_unload() {
    builtin emulate -L zsh

    # Reset global environment variables.
    zplugins_envvar_restore gcloud GCLOUD_SDK_HOME
}
