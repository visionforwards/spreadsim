class @Spreadsim.State

  @widget
  @last_state = {}

  @get_session_id: ->
    window.gon.trading_session.id

  @save: ->
    @widget.save (state)=>
      unless _.isEqual(@last_state, state)
        @last_state = state
        @send_last_state()

  @send_last_state: ->
    $.ajax
      url: "/trading_sessions/#{@get_session_id()}/update_state"
      type: 'POST'
      data:
        state: JSON.stringify(@last_state)
