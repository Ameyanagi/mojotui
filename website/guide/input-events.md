# Input and events

Terminal input is an asynchronous stream of bytes, not a sequence of perfectly aligned key events. The parser is incremental and must tolerate partial sequences and multiple events arriving together.

## Event categories

The event layer covers keyboard input, mouse interaction, resize, focus changes and bracketed paste. Where the terminal protocol provides the information, key events can distinguish press, release and repeat.

## Bounded queues

The event queue is bounded. Input that must not be lost—such as key and paste data—must receive backpressure or an explicit overflow result. Coalescible events such as resize, redraw, focus and mouse movement can be combined by stable key.

## Application delivery

The event reactor produces typed events. The application host turns those into concrete application messages. Background adapters should never mutate the application model directly.

## Escape handling

Escape sequences require a configurable timeout because a lone Escape key and the beginning of a longer terminal sequence share a prefix.

[Terminal assumptions](https://github.com/zharia/mojotui/blob/main/docs/terminals.md)
