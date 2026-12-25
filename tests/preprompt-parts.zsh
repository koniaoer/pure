#!/usr/bin/env zsh
# Tests for removing individual preprompt parts via zstyle.

source "${0:A:h}/test-helper.zsh"

# test-helper stubs out the render function, so source pure.zsh again
# to restore the real prompt_pure_preprompt_render.
source ./pure.zsh

# The render function reads optional prompt state that is not set here.
set +u

typeset -gA prompt_pure_vcs_info
prompt_pure_vcs_info[action]='rebase'
prompt_pure_git_arrows='⇡'
prompt_pure_cmd_exec_time='5s'
prompt_pure_git_stash=''
prompt_pure_username='user'
prompt_pure_host='host'
prompt_pure_path='/tmp'

# By default, all three parts are shown.
prompt_pure_preprompt_render precmd
assert_equal 'rebase' "$psvar[16]" 'git action shown by default'
assert_equal '⇡' "$psvar[17]" 'git arrows shown by default'
assert_equal '5s' "$psvar[19]" 'execution time shown by default'

# Each part can be removed individually.
zstyle ':prompt:pure:git:action' show no
prompt_pure_preprompt_render precmd
assert_empty "$psvar[16]" 'git action hidden with show no'
assert_equal '⇡' "$psvar[17]" 'git arrows still shown'
assert_equal '5s' "$psvar[19]" 'execution time still shown'

zstyle ':prompt:pure:git:arrow' show no
zstyle ':prompt:pure:execution_time' show no
prompt_pure_preprompt_render precmd
assert_empty "$psvar[16]" 'git action hidden with show no'
assert_empty "$psvar[17]" 'git arrows hidden with show no'
assert_empty "$psvar[19]" 'execution time hidden with show no'

# Setting show yes restores the parts.
zstyle ':prompt:pure:git:action' show yes
zstyle ':prompt:pure:git:arrow' show yes
zstyle ':prompt:pure:execution_time' show yes
prompt_pure_preprompt_render precmd
assert_equal 'rebase' "$psvar[16]" 'git action restored with show yes'
assert_equal '⇡' "$psvar[17]" 'git arrows restored with show yes'
assert_equal '5s' "$psvar[19]" 'execution time restored with show yes'

print 'preprompt-parts: ok'
