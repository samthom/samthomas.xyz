;;; package to publish the org mode static webiste
(require 'ox-publish)

(setq org-publish-project-alist
      `(("pages"
	 :base-directory "~/Documents/Projects/samthomas.xyz/org"
	 :base-extension "org"
	 :recursive t
	 :publishing-directory "~/Documents/Projects/samthomas.xyz/html"
	 :publishing-function org-html-publish-to-html)

	("static"
	 :base-directory "~/Documents/Projects/samthomas.xyz/org"
	 :base-extension "css\\|txt\\|jpg\\|gif\\|png"
	 :recursive t
	 :publishing-directory "~/Documents/Projects/samthomas.xyz/html"
	 :publishing-function org-publish-attachment)

	("samthomas.xyz" :components ("pages" "static"))))




