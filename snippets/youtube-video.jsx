export const YouTubeVideo = ({ id, title }) => {
  const [allowed, setAllowed] = useState(false)
  const [pressed, setPressed] = useState(false)
  const playerRef = useRef(null)
  const noteId = `flox-video-note-${id}`
  useEffect(() => {
    let mounted = true
    window._hsp ||= []
    window._hsp.push([
      'addPrivacyConsentListener',
      (consent) => {
        if (mounted) setAllowed(consent?.categories?.functionality === true)
      }
    ])
    return () => {
      mounted = false
    }
  }, [])
  useEffect(() => {
    if (pressed) playerRef.current?.focus()
  }, [pressed])
  const showPlayer = pressed || allowed
  return (
    <div className="flox-video">
      <div className="flox-video-frame">
        {showPlayer ? (
          <iframe
            ref={playerRef}
            className="flox-video-player"
            src={`https://www.youtube-nocookie.com/embed/${id}${pressed ? '?autoplay=1' : ''}`}
            title={title}
            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
            allowFullScreen
            referrerPolicy="strict-origin-when-cross-origin"
          />
        ) : (
          <button
            type="button"
            className="flox-video-preview"
            aria-label={`Play video: ${title}`}
            aria-describedby={noteId}
            onClick={() => setPressed(true)}
          >
            <span className="flox-video-title" aria-hidden="true">
              {title}
            </span>
            <span className="flox-video-label" aria-hidden="true">
              <span className="flox-video-icon" />
              Play video
            </span>
          </button>
        )}
      </div>
      {!showPlayer && (
        <p id={noteId} className="flox-video-note">
          When you play the video, your browser sends your IP address and the address of this website to Google, which runs YouTube, and YouTube stores data in your browser to run the player. Google may combine what it receives with other information it has about you.{' '}
          <a href="https://policies.google.com/privacy" target="_blank" rel="noopener noreferrer">Google's privacy policy</a>
        </p>
      )}
    </div>
  )
}
