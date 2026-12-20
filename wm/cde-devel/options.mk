# $NetBSD$

PKG_OPTIONS_VAR=	PKG_OPTIONS.cde-devel

PKG_SUPPORTED_OPTIONS=	nls pam
.if ${OPSYS} == "NetBSD" || ${OPSYS} == "Linux"
PKG_SUGGESTED_OPTIONS=	pam
.else
PKG_SUGGESTED_OPTIONS=
.endif

PLIST_VARS+=		nls pam

.include "../../mk/bsd.options.mk"

#
# Native Language Support
#
.if !empty(PKG_OPTIONS:Mnls)
.  include "../../devel/gettext-tools/buildlink3.mk"
USE_TOOLS+=		msgfmt

.  for lang in french german italian japanese spanish
CONFIGURE_ARGS+=	--enable-${lang}
.  endfor

PLIST.nls=		yes
.endif

#
# PAM support
#
.if !empty(PKG_OPTIONS:Mpam)
.  include "../../mk/pam.buildlink3.mk"
DEPENDS+=		pam-pwauth_suid-[0-9]*:../../security/pam-pwauth_suid

CONFIGURE_ENV+=		ac_cv_lib_pam_pam_start=yes

PAMDIR=			share/examples/pam.d
CONFIGURE_ARGS+=	--with-pam-dir=${PREFIX}/${PAMDIR}
.  if ${OPSYS} == "NetBSD"
SUBST_CLASSES+=		pam-path
SUBST_STAGE.pam-path=	pre-configure
SUBST_FILES.pam-path=	programs/dtlogin/config/dtlogin.in programs/dtsession/config/dtsession.in
SUBST_SED.pam-path=	-e 's,/usr/pkg/lib/security/,${PREFIX}/lib/security/,g'
SUBST_NOOP_OK.pam-path=	yes
.  endif
INSTALLATION_DIRS+=	${PAMDIR}
PLIST.pam=		yes
PLIST_SUBST+=		PAMDIR=${PAMDIR:Q}

# Upstream installs dtlogin and dtsession. Keep the legacy cde example too.
post-install: install-cde-pam-example

.PHONY: install-cde-pam-example
install-cde-pam-example:
	${INSTALL_DATA} ${WRKSRC}/lib/pam/libpam/pam.conf \
		${DESTDIR}${PREFIX}/${PAMDIR}/cde
.else

CONFIGURE_ENV+=		ac_cv_lib_pam_pam_start=no
SPECIAL_PERMS+=		${PREFIX}/dt/bin/dtsession ${SETUID_ROOT_PERMS}
.endif
