#!/bin/bash
set -eu # Increase bash strictness
shopt -s globstar # Enable globstar

if [[ -n "${GITHUB_WORKSPACE}" ]]; then
  cd "${GITHUB_WORKSPACE}/${INPUT_WORKDIR}" || exit
fi

export REVIEWDOG_GITHUB_API_TOKEN="${INPUT_GITHUB_TOKEN}"

export REVIEWDOG_VERSION=v0.14.1

echo "[action-pylint] Installing reviewdog..."
case "$(uname -s)" in
  Linux)  reviewdog_os="Linux" ;;
  Darwin) reviewdog_os="Darwin" ;;
  *) echo "[action-pylint] Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  x86_64|i86pc)     reviewdog_arch="x86_64" ;;
  i386|i686|x86)    reviewdog_arch="i386" ;;
  aarch64|arm64)    reviewdog_arch="arm64" ;;
  armv6*)           reviewdog_arch="armv6" ;;
  *) echo "[action-pylint] Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

reviewdog_asset="reviewdog_${REVIEWDOG_VERSION#v}_${reviewdog_os}_${reviewdog_arch}.tar.gz"
reviewdog_url="https://github.com/reviewdog/reviewdog/releases/download/${REVIEWDOG_VERSION}"

reviewdog_tmp="$(mktemp -d)"
trap 'rm -rf -- "${reviewdog_tmp}"' EXIT

wget -q -O "${reviewdog_tmp}/${reviewdog_asset}" "${reviewdog_url}/${reviewdog_asset}"

wget -q -O "${reviewdog_tmp}/checksums.txt" "${reviewdog_url}/checksums.txt"
expected_sha256="$(awk -v f="${reviewdog_asset}" '$2 == f {print $1}' "${reviewdog_tmp}/checksums.txt")"
if command -v sha256sum >/dev/null 2>&1; then
  actual_sha256="$(sha256sum "${reviewdog_tmp}/${reviewdog_asset}" | awk '{print $1}')"
else
  actual_sha256="$(shasum -a 256 "${reviewdog_tmp}/${reviewdog_asset}" | awk '{print $1}')"
fi
if [[ -z "${expected_sha256}" || "${actual_sha256}" != "${expected_sha256}" ]]; then
  echo "[action-pylint] Checksum verification failed for ${reviewdog_asset}" >&2
  echo "[action-pylint] Expected: ${expected_sha256:-<none>}" >&2
  echo "[action-pylint] Got:      ${actual_sha256}" >&2
  exit 1
fi

tar -xzf "${reviewdog_tmp}/${reviewdog_asset}" -C "${reviewdog_tmp}" reviewdog
install "${reviewdog_tmp}/reviewdog" /tmp/reviewdog

if [[ "$(which pylint)" == "" ]]; then
  echo "[action-pylint] Installing pylint package..."
  python -m pip install --upgrade pylint
fi
echo "[action-pylint] pylint version:"
pylint --version

rcfile_option=()
if [[ "$INPUT_PYLINT_RC" != "" ]]; then
  # Do not supply the rcfile option if it is not provided
  rcfile_option=(--rcfile="${INPUT_PYLINT_RC}")
fi

# Split user-provided args into words without glob expansion
set -f
read -r -a pylint_args <<< "${INPUT_PYLINT_ARGS}"
read -r -a reviewdog_flags <<< "${INPUT_REVIEWDOG_FLAGS}"
set +f

echo "[action-pylint] Checking python code with the pylint linter and reviewdog..."
exit_val="0"

pylint --score n "${rcfile_option[@]}" "${pylint_args[@]}" ${INPUT_GLOB_PATTERN} 2>&1 | # Removes ansi codes see https://github.com/reviewdog/errorformat/issues/51
  /tmp/reviewdog -efm="%f:%l:%c: %m" \
    -name="${INPUT_TOOL_NAME}" \
    -reporter="${INPUT_REPORTER}" \
    -filter-mode="${INPUT_FILTER_MODE}" \
    -fail-on-error="${INPUT_FAIL_ON_ERROR}" \
    -level="${INPUT_LEVEL}" \
    "${reviewdog_flags[@]}" || exit_val="$?"

echo "[action-pylint] Clean up reviewdog..."
rm /tmp/reviewdog

if [[ "${exit_val}" -ne '0' ]]; then
  exit 1
fi
