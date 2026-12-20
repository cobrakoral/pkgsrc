# $NetBSD$

# To select a snapshot from an up-to-date checkout, run
# sh files/pin-snapshot.sh /path/to/cde master, then make distinfo.
# Request "Download Snapshot" on the SourceForge commit page first.
.include "snapshot.mk"

DISTNAME=	cdesktopenv-code-${CDE_REVISION}
PKGNAME=	cde-devel-${CDE_VERSION}
CATEGORIES=	wm x11
MASTER_SITES=	-https://sourceforge.net/code-snapshots/git/c/cd/cdesktopenv/code.git/${DISTNAME}${EXTRACT_SUFX}?download=1
EXTRACT_SUFX=	.zip

MAINTAINER=	pkgsrc-users@NetBSD.org
HOMEPAGE=	https://cdesktopenv.sourceforge.net/
COMMENT=	Common Desktop Environment (development snapshot)
LICENSE=	gnu-lgpl-v2

CONFLICTS+=	cde-[0-9]*

WRKSRC=		${WRKDIR}/${DISTNAME}/cde

.include "../../mk/bsd.fast.prefs.mk"

USE_LANGUAGES=	c c++
USE_LIBTOOL=	yes
USE_TOOLS+=	aclocal autoconf automake autoreconf
USE_TOOLS+=	awk:run bdftopcf gettext gmake gzip ksh
USE_TOOLS+=	lex mkfontdir patch perl pkg-config yacc

PTHREAD_AUTO_VARS=		yes
BUILDLINK_TRANSFORM+=		rm:-pthread
BUILDLINK_PASSTHRU_DIRS+=	${PREFIX}/dt/lib

DEPENDS+=	ksh93-[0-9]*:../../shells/ksh93
.for dpi in 75 100
DEPENDS+=	font-adobe-${dpi}dpi-[0-9]*:../../fonts/font-adobe-${dpi}dpi
.endfor
.if ${X11_TYPE} == "modular"
DEPENDS+=	xinit-[0-9]*:../../x11/xinit
DEPENDS+=	xrdb-[0-9]*:../../x11/xrdb
DEPENDS+=	xset-[0-9]*:../../x11/xset
DEPENDS+=	sessreg-[0-9]*:../../x11/sessreg
.endif
TOOL_DEPENDS+=	gettext-m4-[0-9]*:../../devel/gettext-m4

GNU_CONFIGURE=		yes
GNU_CONFIGURE_PREFIX=	${PREFIX}/dt
CONFIGURE_ENV+=		ac_cv_path_KSH=${PREFIX}/bin/ksh93
CONFIGURE_ENV+=		GZIP=${GZIP_CMD:Q}
CONFIGURE_ARGS+=	MAKE=${MAKE_PROGRAM:Q}
CONFIGURE_ARGS+=	--with-x
CONFIGURE_ARGS+=	--with-tcl=${BUILDLINK_PREFIX.tcl}/lib
CONFIGURE_ARGS+=	--sysconfdir=${PKG_SYSCONFDIR}/dt
CONFIGURE_ARGS+=	--with-cde-config-dir=${PKG_SYSCONFDIR}/dt
CONFIGURE_ARGS+=	--with-cde-state-dir=${VARBASE}/dt
# Stage ordinary executables. pkgsrc applies final owner and mode.
CONFIGURE_ARGS+=	--disable-dtappgather-setuid
CONFIGURE_ARGS+=	--disable-dtsession-setuid
CONFIGURE_ARGS+=	--disable-dtterm-setuid
CONFIGURE_ARGS+=	--disable-dtmail-setgid
CONFIGURE_ARGS+=	--with-utmp-file=${VARBASE}/run/utmp
CONFIGURE_ARGS+=	--with-wtmp-file=${VARBASE}/log/wtmp

.include "options.mk"

# DtHelp installs a locale database named for the host system.
PLIST_VARS+=	lcx
.if ${OPSYS} == "NetBSD" || ${OPSYS} == "FreeBSD" || ${OPSYS} == "OpenBSD" || \
    ${OPSYS} == "Linux" || ${OPSYS} == "SunOS" || ${OPSYS} == "AIX"
PLIST.lcx=	yes
.endif

REPLACE_PERL+=	programs/dtinfo/tools/bin/ccdate

SUBST_CLASSES+=		paths
SUBST_STAGE.paths=	pre-configure
SUBST_FILES.paths+=	pkgsrc/cde.desktop pkgsrc/startcde pkgsrc/README.*
SUBST_VARS.paths=	PREFIX
SUBST_MESSAGE.paths=	Replacing path placeholders.

MAKE_ENV+=	x_includes=${X11BASE}/include
MAKE_FLAGS+=	YACC=${YACC:Q}
MAKE_FLAGS+=	PERL=${PERL5:Q}
MAKE_FLAGS+=	LDFLAGS=${LDFLAGS:M*:Q}
MAKE_FLAGS+=	XBINDIR=${X11BASE}/bin

# NetBSD's fortified unistd.h defines getcwd(), as does bundled libast.
# Keep the pkgsrc hardening flags for the rest of CDE.
.if ${OPSYS} == "NetBSD"
KSH93_CFLAGS=	${CFLAGS} -U_FORTIFY_SOURCE
MAKE_FLAGS+=	KSH93_CFLAGS=${KSH93_CFLAGS:Q}
.endif

INSTALL_MAKE_FLAGS+=	fontaliasesconfdir=${PREFIX}/dt/share/cde/fontaliases

SPECIAL_PERMS+=	${PREFIX}/dt/bin/dtterm ${SETUID_ROOT_PERMS}
SPECIAL_PERMS+=	${PREFIX}/dt/bin/dtappgather ${SETUID_ROOT_PERMS}
SPECIAL_PERMS+=	${PREFIX}/dt/bin/dtmail ${REAL_ROOT_USER} mail 2755

RCD_SCRIPTS=	dtlogin

# dtlogin searches the administrator font directory before the factory data.
.for i in .alias .dir
CONF_FILES+=	${PREFIX}/dt/share/cde/fontaliases/fonts${i} \
		${PKG_SYSCONFDIR}/dt/cde/fontaliases/fonts${i}
.endfor

BUILD_DEFS+=		VARBASE
OWN_DIRS+=		${VARBASE}/dt
# dtappgather creates per-session directories under these parents.
# Users need to traverse the parents after dtappgather drops privileges.
.for d in dt/appconfig/appmanager dt/tmp
OWN_DIRS_PERMS+=	${VARBASE}/${d} ${REAL_ROOT_USER} ${REAL_ROOT_GROUP} 0755
.endfor
OWN_DIRS_PERMS+=	${VARBASE}/spool/calendar ${REAL_ROOT_USER} ${REAL_ROOT_GROUP} 0770
OWN_DIRS+=		${PKG_SYSCONFDIR}/dt/config
OWN_DIRS+=		${PKG_SYSCONFDIR}/dt/config/Xsession.d
OWN_DIRS+=		${PKG_SYSCONFDIR}/dt/cde/fontaliases

INSTALLATION_DIRS+=	bin share/doc/cde share/xsessions

post-extract:
	${RUN}${MKDIR} ${WRKSRC}/pkgsrc
	${RUN}${CP} ${FILESDIR}/startcde.sh ${WRKSRC}/pkgsrc/startcde
.for f in cde.desktop README.*
	${RUN}${CP} ${FILESDIR}/${f} ${WRKSRC}/pkgsrc
.endfor

# Legacy code, action definitions and help text still contain literal paths.
# Preserve executable modes when editing scripts from the snapshot.
pre-configure:
	${RUN}cd ${WRKSRC} && ${FIND} doc lib programs \
		\( -path programs/dtksh/ksh93 -o -path programs/dtlogin \) -prune -o -type f \
		-exec ${GREP} -IlE '/usr/bin/X11|/usr/dt|/etc/dt' {} + | \
	while IFS= read -r f; do \
		${SED} -e 's,/usr/bin/X11,${X11BASE}/bin,g' \
			-e 's,/usr/dt,${PREFIX}/dt,g' \
			-e 's,/etc/dt,${PKG_SYSCONFDIR}/dt,g' \
			"${WRKSRC}/$$f" > "${WRKDIR}/cde-paths.tmp" && \
		${CAT} "${WRKDIR}/cde-paths.tmp" > "${WRKSRC}/$$f" || exit 1; \
	done
	cd ${WRKSRC} && autoreconf -fiv

post-install:
	${RUN}${FIND} ${DESTDIR}${PREFIX}/dt -type f -perm -111 -exec	\
		${STRIP} --strip-unneeded {} \; 2>/dev/null
	${INSTALL_SCRIPT} ${WRKSRC}/pkgsrc/startcde ${DESTDIR}${PREFIX}/bin
	${INSTALL_DATA} ${WRKSRC}/pkgsrc/cde.desktop	\
		${DESTDIR}${PREFIX}/share/xsessions
.for f in CONTRIBUTORS COPYING HISTORY README.md
	${RUN}${MV} ${DESTDIR}${PREFIX}/dt/${f}		\
		${DESTDIR}${PREFIX}/share/doc/cde
.endfor
	${INSTALL_DATA} ${WRKSRC}/pkgsrc/README.* ${DESTDIR}${PREFIX}/share/doc/cde

.include "../../x11/libXScrnSaver/buildlink3.mk"
.include "../../x11/libXinerama/buildlink3.mk"
.include "../../x11/libXrandr/buildlink3.mk"
.include "../../x11/libXdmcp/buildlink3.mk"
.include "../../x11/xbitmaps/buildlink3.mk"
.include "../../x11/libXmu/buildlink3.mk"
.include "../../x11/libXau/buildlink3.mk"
.include "../../x11/libSM/buildlink3.mk"

.include "../../converters/libiconv/buildlink3.mk"
.include "../../devel/gettext-lib/buildlink3.mk"
.include "../../databases/lmdb/buildlink3.mk"
.include "../../textproc/opensp/buildlink3.mk"
.include "../../fonts/fontconfig/buildlink3.mk"
.include "../../lang/tcl/buildlink3.mk"
.include "../../mk/pthread.buildlink3.mk"
.include "../../mk/motif.buildlink3.mk"
.include "../../mk/jpeg.buildlink3.mk"
.include "../../mk/bsd.pkg.mk"
