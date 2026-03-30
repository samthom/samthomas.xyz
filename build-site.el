;;; package to publish the org mode static webiste

;; Set the package installation directory so that packages aren't stored in the
;; ~/.emacs.d/elpa path.
(require 'package)
(setq package-user-dir (expand-file-name "./.packages"))
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))

;; Initialize the package system
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; Install dependencies
(package-install 'htmlize)

(require 'ox-publish)

;;; Code:

(setq org-html-validation-link nil
      org-html-doctype "html5"
      org-html-html5-fancy t
      org-html-head-include-scripts nil
      org-html-head-include-default-style nil
      
      ;; Custom html components for style, header and footer
      org-html-head "<link rel=\"stylesheet\" href=\"https://cdn.simplecss.org/simple.min.css\" />"
      ;; org-html-head "<link rel=\"stylesheet\" href=\"./style.css\" type=\"text/css\"/>"
     
)


(setq org-publish-project-alist
      `(("pages"
	 :base-directory "~/Documents/Projects/samthomas.xyz/content"
	 :base-extension "org"
	 :recursive t
	 :with-author nil
	 :with-creator t
	 :section-numbers nil
	 :with-toc nil
	 :time-stamp-file nil
	 :publishing-directory "~/Documents/Projects/samthomas.xyz/build"
	 :publishing-function org-html-publish-to-html)

	("static"
	 :base-directory "~/Documents/Projects/samthomas.xyz/content"
	 :base-extension "css\\|txt\\|jpg\\|gif\\|png"
	 :recursive t
	 :publishing-directory "~/Documents/Projects/samthomas.xyz/build"
	 :publishing-function org-publish-attachment)

	("samthomas.xyz" :components ("pages" "static"))))


(org-publish-all t)

(message "Build complete!")
