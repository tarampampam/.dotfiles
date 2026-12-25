#!/usr/bin/env bash

largest-files() { find . -type f -printf '%s\t%p\n' | sort -nr | head -10; }

docker-clean-all() {
	if [[ "$1" == "-h" || "$1" == "--help" ]]; then
		echo "${FUNCNAME[0]}: remove all docker containers, images, volumes, and builder caches. Use with caution!"
		return
	fi

	# remove all containers
	local runtimeIDs
	runtimeIDs="$(docker ps -a -q)"
	if [[ -n "$runtimeIDs" ]]; then
		# shellcheck disable=SC2086
		docker stop $runtimeIDs
		# shellcheck disable=SC2086
		docker rm $runtimeIDs
	fi

	# remove all images
	local imageIDs
	imageIDs="$(docker images -a -q)"
	if [[ -n "$imageIDs" ]]; then
		# shellcheck disable=SC2086
		docker rmi -f $imageIDs
	fi

	# prune networks, build cache and dangling leftovers
	docker system prune -f && docker volume prune -f

	# remove all volumes
	local volumeIDs
	volumeIDs="$(docker volume ls -q)"
	if [[ -n "$volumeIDs" ]]; then
		# shellcheck disable=SC2086
		docker volume rm $volumeIDs
	fi

	# remove all builder caches
	docker builder prune -a -f
}

docker-kill-all() {
	local funcName="${FUNCNAME[0]}"

	if [[ "$1" == "-h" || "$1" == "--help" ]]; then
		echo "${funcName}: kill all running docker containers"
		return
	fi

	local ids
	ids="$(docker ps -q)"
	if [[ -z "$ids" ]]; then
		echo >&2 "${funcName}: nothing to kill"
	else
		# shellcheck disable=SC2086
		docker kill $ids
	fi
}
