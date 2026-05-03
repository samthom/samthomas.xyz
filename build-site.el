;;; build-site.el -- build and publish the org mode static webiste -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Sam Thomas

;; Author: Sam Thomas
;; Keywords: tools, publishing, blog
;; Version: 0.1
;; Package-Requires: ((emacs "29.4"))

;;; Commentary:

;; This is a script that going to run independently to build html blog
;; from org files using org html export.This is to be run on a headless Emacs
;; instance isolated from the Emacs instance configured with other settings.


;;; Code:

;; Set the package installation directory so that packages aren't stored in the
;; ~/.emacs.d/elpa path.
(require 'package)
(setq package-user-dir (expand-file-name "./.packages"))
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))

(let* ((root (file-name-directory
              (or load-file-name
                  buffer-file-name
                  default-directory)))
       (lisp-dir (expand-file-name "lisp" root)))

  (add-to-list 'load-path lisp-dir)

  (message "Loading from: %s" lisp-dir)

  (require 'sam-org-blog))

;; Declaring some functions and vars exported from `sam-org-blog` to avoid
;; warning from Emacs UI. Because this is a script runnnig independently of Emacs instance
;; the lib is not loaded in here.
(declare-function sam/org-src-to-highlightjs "sam-org-blog")
(defvar sam/sitemap-exclude-files)
(defvar sam/org-flat-pages)

;; Initialize the package system
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; Install dependencies
(package-install 'htmlize)

(require 'ox-publish)

;;; Custom function settings
(setq sam/sitemap-exclude-files '("about.org" "draft.org"))
(setq sam/org-flat-pages '("index"))


;;; Project property settings
;;
;; Contains all the sub projects to be included in the export.
;; Have to different modules. One is for org files and another for static files
;; such as images and css style files.
(setq org-publish-project-alist
      `(("pages"
	 :base-directory "~/Documents/Projects/samthomas.xyz/content"
	 :base-extension "org"
	 :recursive t
	 :with-author nil
	 ;; :with-creator t ;; To show that I am using emacs org mode in the footer
	 :section-numbers nil
	 :with-toc nil
	 :time-stamp-file nil
	 :publishing-directory "~/Documents/Projects/samthomas.xyz/build"
	 ;; Custom publishing function is used for desired build. Pages are exported to `./posts/<topic>/index.html`.
	 ;; This helps with clean routing when hosted statically.
	 :publishing-function sam/org-html-publish-to-html

	 ;; https://www.gnu.org/software//emacs/manual/html_node/org/Site-map.html
	 ;; Refer official docs for extending this configuration.
	 :auto-sitemap t
         :sitemap-filename "index.org"
         :sitemap-title "Posts"
         :sitemap-sort-files anti-chronologically
	 ;; Custom sitemap-function for filtering excluded files from sitemap entries.
	 :sitemap-function sam/org-sitemap-function
	 ;; Custom function to modify the sitemap entries according to my liking.
	 :sitemap-format-entry sam/org-sitemap-format-entry
         :sitemap-style list
	 )

	("static"
	 :base-directory "~/Documents/Projects/samthomas.xyz/content"
	 :base-extension "css\\|txt\\|jpg\\|gif\\|png"
	 :recursive t
	 :publishing-directory "~/Documents/Projects/samthomas.xyz/build"
	 :publishing-function org-publish-attachment)

	("samthomas.xyz" :components ("pages" "static"))))

;; Custom properties to be considered when org is exported to html backend
;;
;; Refer https://orgmode.org/manual/Publishing-options.html#HTML-specific-properties-1 for more options
(setq org-html-validation-link nil
      org-html-doctype "html5"
      org-html-html5-fancy t
      org-html-head-include-scripts nil
      org-html-head-include-default-style nil
      
      ;; Custom html components for style, header and footer
      org-html-head
      "<link rel=\"stylesheet\" href=\"https://cdn.jsdelivr.net/npm/sakura.css/css/sakura-dark.css\" type=\"text/css\">
       <link rel=\"stylesheet\" href=\"https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/styles/arta.min.css\">
       <script src=\"https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/highlight.min.js\"></script>
       <script>hljs.highlightAll();</script>
       <link rel=\"stylesheet\" href=\"/style.css\" type=\"text/css\"/>"

      org-html-preamble
      "<nav class=\"navbar\">
         <div class=\"nav-left\">
           <a href=\"/\"><b>Sam Thomas</b></a>
         </div>

         <div class=\"nav-right\">
           [<a href=\"/\">posts</a>
           <a href=\"/about\">about</a>]
         </div>
       </nav>"
      
      )

;; Hooks for adding functions to execute on top of transcoded string.
(add-to-list 'org-export-filter-final-output-functions
             #'sam/org-src-to-highlightjs)


(org-publish-all t)

(message "Build complete!")

(provide 'build-site)

;;; build-site.el ends here
