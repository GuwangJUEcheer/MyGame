package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getTimer;
   
   public class Ninja3v3InviteWindow extends UIWindow
   {
      
      private static const ORANGE:uint = 14252602;
      
      private static const VIEW_HEIGHT:Number = 316;
      
      private static const ROW_STEP:Number = 52;
      
      private var _input:MTextInput2;
      
      private var _resultList:ScrollPane;
      
      private var _result:Sprite;
      
      private var _searchTimes:Array = [];
      
      public function Ninja3v3InviteWindow()
      {
         super(720,470,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "3v3小队 · 搜索并邀请玩家";
         addChild(label("搜索：",12,13481895,true,_contentBg.x + 18,_contentBg.y + 30,52));
         _input = new MTextInput2();
         _input.enableInput = true;
         _input.maxChars = 16;
         _input.setSize(270,24);
         _input.align = "left";
         _input.x = _contentBg.x + 70;
         _input.y = _contentBg.y + 27;
         addChild(_input);
         var search:MButton3 = BaseUtil.getButton("搜索");
         search.x = _contentBg.x + 350;
         search.y = _contentBg.y + 27;
         search.width = 82;
         search.addEventListener(MouseEvent.CLICK,onSearch,false,0,true);
         addChild(search);
         addChild(label("10秒内最多搜索2次",12,10066329,false,_contentBg.x + 448,_contentBg.y + 30,170));
         _result = new Sprite();
         _resultList = new ScrollPane();
         _resultList.x = _contentBg.x + 14;
         _resultList.y = _contentBg.y + 57;
         _resultList.width = 674;
         _resultList.height = VIEW_HEIGHT;
         _resultList.horizontalScrollPolicy = ScrollPolicy.OFF;
         _resultList.verticalScrollPolicy = ScrollPolicy.AUTO;
         _resultList.verticalLineScrollSize = ROW_STEP;
         _resultList.source = _result;
         addChild(_resultList);
         var close:MButton3 = BaseUtil.getButton("关闭");
         close.width = 90;
         close.x = 315;
         close.y = 442;
         close.addEventListener(MouseEvent.CLICK,onBottomClose,false,0,true);
         addChild(close);
         setResults([]);
      }
      
      public function startRefresh() : void
      {
         setResults([]);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
      }
      
      private function onBottomClose(param1:MouseEvent) : void
      {
         onCloseBtnClick(param1);
      }
      
      public function setResults(param1:Array) : void
      {
         clear(_result);
         _result.graphics.clear();
         _result.graphics.beginFill(0,0);
         if(!param1 || param1.length == 0)
         {
            _result.graphics.drawRect(0,0,646,VIEW_HEIGHT);
            _result.graphics.endFill();
            _result.addChild(label("请输入角色名，点击搜索按钮进行搜索",12,10066329,false,145,115,350,"center"));
            _resultList.update();
            return;
         }
         var i:int = 0;
         while(i < param1.length)
         {
            addPlayerRow(param1[i],0,i * ROW_STEP);
            i++;
         }
         var contentHeight:Number = param1.length * ROW_STEP;
         _result.graphics.drawRect(0,0,646,Math.max(VIEW_HEIGHT,contentHeight));
         _result.graphics.endFill();
         _resultList.update();
         _resultList.verticalScrollPosition = 0;
      }
      
      public function updateMembership(param1:int, param2:Boolean) : void
      {
         var row:Sprite = _result.getChildByName("player_" + param1) as Sprite;
         if(!row)
         {
            return;
         }
         var state:TextField = row.getChildByName("teamState") as TextField;
         if(state)
         {
            state.text = state.text.replace(" · 已有小队","") + (param2 ? " · 已有小队" : "");
         }
         var invite:MButton3 = row.getChildByName("invite_" + param1) as MButton3;
         if(invite)
         {
            invite.enabled = !param2 && Boolean(state) && state.text.indexOf("在线") >= 0 && param1 != API.dataCenter.stats.id;
         }
      }
      
      private function addPlayerRow(param1:Object, param2:Number, param3:Number) : void
      {
         var row:Sprite = new Sprite();
         row.name = "player_" + param1.charId;
         row.x = param2;
         row.y = param3;
         row.graphics.lineStyle(1,ORANGE,0.25);
         row.graphics.beginFill(2232845,0.9);
         row.graphics.drawRoundRect(0,0,646,50,10,10);
         row.graphics.endFill();
         row.addEventListener(MouseEvent.MOUSE_OVER,onRowOver,false,0,true);
         row.addEventListener(MouseEvent.MOUSE_OUT,onRowOut,false,0,true);
         _result.addChild(row);
         if(param1.face > 0)
         {
            var head:PortraitHead = new PortraitHead(false,42,42,PortraitHead.TYPE_CHAR);
            head.skin = param1.face;
            head.x = 5;
            head.y = 4;
            row.addChild(head);
         }
         row.addChild(label(param1.name + "  Lv." + param1.level,12,15258820,true,55,5,230));
         row.addChild(label(param1.family ? "家族：" + param1.family : "暂无家族",12,11111288,false,55,27,220));
         var state:String = param1.online ? param1.channelId + "线 在线" : "离线";
         if(param1.inTeam)
         {
            state += " · 已有小队";
         }
         var stateText:TextField = label(state,12,param1.online ? 6732650 : 10066329,true,286,15,140,"center");
         stateText.name = "teamState";
         row.addChild(stateText);
         var view:MButton3 = BaseUtil.getButton("查看");
         view.name = String(param1.charId);
         view.width = 66;
         view.x = 447;
         view.y = 13;
         view.enabled = param1.online;
         view.addEventListener(MouseEvent.CLICK,onView,false,0,true);
         row.addChild(view);
         var invite:MButton3 = BaseUtil.getButton("邀请");
         invite.name = "invite_" + param1.charId;
         invite.width = 78;
         invite.x = 537;
         invite.y = 13;
         invite.enabled = Boolean(param1.online) && !param1.inTeam && !param1.self;
         invite.addEventListener(MouseEvent.CLICK,onInvite,false,0,true);
         row.addChild(invite);
      }
      
      private function onSearch(param1:MouseEvent) : void
      {
         if(!_input || !_input.text || _input.text.replace(/^\s+|\s+$/g,"").length == 0)
         {
            API.ui.addNotice("请输入角色名");
            return;
         }
         var now:int = getTimer();
         while(_searchTimes.length > 0 && now - int(_searchTimes[0]) >= 10000)
         {
            _searchTimes.shift();
         }
         if(_searchTimes.length >= 2)
         {
            API.ui.addNotice("搜索过于频繁，10秒内最多搜索2次");
            return;
         }
         _searchTimes.push(now);
         API.client.requestNinja3v3SearchPlayers(_input.text);
      }
      
      private function onInvite(param1:MouseEvent) : void
      {
         API.client.requestNinja3v3InvitePlayer(int(String(param1.currentTarget.name).replace("invite_","")));
      }
      
      private function onView(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(int(param1.currentTarget.name));
      }
      
      private function onRowOver(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).alpha = 1;
         Sprite(param1.currentTarget).filters = [new GlowFilter(ORANGE,0.8,5,5,2)];
      }
      
      private function onRowOut(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).filters = [];
      }
      
      private function label(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:String = "left") : TextField
      {
         var tf:TextField = new TextField();
         tf.x = param5;
         tf.y = param6;
         tf.width = param7;
         tf.height = 23;
         tf.mouseEnabled = false;
         tf.defaultTextFormat = new TextFormat("_sans",param2,param3,param4,null,null,null,null,null,param8);
         tf.text = param1;
         return tf;
      }
      
      private function clear(param1:Sprite) : void
      {
         while(param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
      }
   }
}

