FILESEXTRAPATHS:prepend := "${THISDIR}/sl1680-optima-2gb:"

SRC_URI:append = " \
	file://weston-sl1680-optima-2gb.ini \
"

do_install:prepend:sl1680-optima-2gb() {
	cp -r ${WORKDIR}/weston-sl1680-optima-2gb.ini ${S}/weston-${MACHINE}.ini
}
