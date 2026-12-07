package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.uiManage.CueManage;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   
   public class CueGird extends Sprite
   {
      
      public static const CUE_GRID_TYPE_NAMES:Array = [CN.CUE_GRID_TYPE_NAMES_HAOYOU,CN.CUE_GRID_TYPE_NAMES_ZUDUI,CN.CUE_GRID_TYPE_NAMES_ZUDUI_1,CN.CUE_GRID_TYPE_NAMES_JIAOYI,CN.CUE_GRID_TYPE_NAMES_SHUANGXIU,CN.CUE_GRID_TYPE_NAMES_JIAZU,CN.CUE_GRID_TYPE_NAMES_JIAZU_1,CN.CUE_GRID_TYPE_NAMES_XIUFU,CN.CUE_GRID_TYPE_QIUHUN_SHENQING,LangUtil.get("SHOUTU_SHENQING"),LangUtil.get("BAISHI_SHENQING"),LangUtil.get("PVP_ZHANBAO_TITLE"),LangUtil.get("ZHONGREN_JOIN_TITLE"),LangUtil.get("CUE_GRID_TYPE_NAMES_JISHOU"),LangUtil.get("HUSONG_FAMILY_HELP_ICON_TIP"),LangUtil.get("ZENGHUA_ICON_TIP")];
      
      public static var TYPE_FRIEND:int = 0;
      
      public static var TYPE_TEAM_INVITE:int = 1;
      
      public static var TYPE_TEAM_APPLY:int = 2;
      
      public static var TYPE_TRADE:int = 3;
      
      public static var TYPE_HEAL:int = 4;
      
      public static var TYPE_FAMILY_INVITE:int = 5;
      
      public static var TYPE_FAMILY_APPLY:int = 6;
      
      public static var TYPE_ITEM_CRASH:int = 7;
      
      public static var TYPE_QIUHUN:int = 8;
      
      public static var TYPE_SHOUTU:int = 9;
      
      public static var TYPE_BAISHI:int = 10;
      
      public static var TYPE_ZHANBAO:int = 11;
      
      public static var TYPE_JOIN_ZHONGREN:int = 12;
      
      public static var TYPE_GOLD_SOLD:int = 13;
      
      public static var TYPE_HUSONG_FAMILY_HELP:int = 14;
      
      public static var TYPE_XIANHUA:int = 15;
      
      private static var FLAG_ID:int = 0;
      
      private static const GRID_CLICK_SIZE:int = 40;
      
      private static const FRIEND_ICON_SIZE:int = 34;
      
      private static const FRIEND_ICON_OFFSET:int = 3;
      
      private var _toolTip:MToolTipText;
      
      private var _data:Object;
      
      private var _icon:DisplayObject;
      
      private var _friendIconLoader:Loader;
      
      private var _type:int;
      
      private var _id:int;
      
      private var gridAnimation:MovieClip;
      
      public function CueGird(param1:int, param2:Object)
      {
         super();
         buttonMode = true;
         this._id = FLAG_ID;
         var _loc4_:int = int(FLAG_ID + 1);
         FLAG_ID = _loc4_;
         this._type = param1;
         this._data = param2;
         this.init(param1);
         addEventListener(MouseEvent.CLICK,this.onClickHand,false,0,true);
      }
      
      private function destroy() : void
      {
         removeEventListener(MouseEvent.CLICK,this.onClickHand);
         if(this._friendIconLoader)
         {
            this._friendIconLoader.contentLoaderInfo.removeEventListener(Event.COMPLETE,this.onFriendIconComplete);
            this._friendIconLoader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR,this.onFriendIconError);
            try
            {
               this._friendIconLoader.close();
            }
            catch(error:Error)
            {
            }
            this._friendIconLoader = null;
         }
         if(Boolean(this._icon) && this._icon.parent == this)
         {
            removeChild(this._icon);
            this._icon = null;
         }
         if(this.gridAnimation)
         {
            removeChild(this.gridAnimation);
            this.gridAnimation = null;
         }
         if(this._toolTip)
         {
            this._toolTip.removeTip();
            this._toolTip = null;
         }
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      public function get type() : Object
      {
         return this._type;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function init(param1:int) : void
      {
         var _loc2_:String = null;
         this.graphics.beginFill(0,0.01);
         this.graphics.drawRect(0,0,GRID_CLICK_SIZE,GRID_CLICK_SIZE);
         this.graphics.endFill();
         switch(param1)
         {
            case TYPE_FRIEND:
               this._icon = this.createFriendFallbackIcon();
               this.loadFriendIcon();
               break;
            case TYPE_TEAM_INVITE:
            case TYPE_TEAM_APPLY:
               _loc2_ = "UISwf_ZuDuiIcon_GridTroopInviteAndApply";
               break;
            case TYPE_TRADE:
               _loc2_ = "UISwf_TradeIcon_GridTradeInvite";
               break;
            case TYPE_HEAL:
               this._icon = PicTool.getDoubleHealBuffIcon();
               break;
            case TYPE_FAMILY_INVITE:
            case TYPE_FAMILY_APPLY:
               _loc2_ = "UISwf_FamillyIcon_GridFamilyInvite";
               break;
            case TYPE_ITEM_CRASH:
               _loc2_ = "UISwf_PoIcon_PoIcon";
               break;
            case TYPE_QIUHUN:
               _loc2_ = "UISwf_QiuhunIcon_QiuhunIcon";
               break;
            case TYPE_SHOUTU:
            case TYPE_BAISHI:
               _loc2_ = "UISwf_ShituIcon_Baishi";
               break;
            case TYPE_ZHANBAO:
               _loc2_ = "UISwf_PvpZhanBao_Icon";
               break;
            case TYPE_JOIN_ZHONGREN:
               _loc2_ = "UISwf_BiWu_Icon";
               break;
            case TYPE_GOLD_SOLD:
               _loc2_ = "UISwf_CashSold_Icon";
               break;
            case TYPE_HUSONG_FAMILY_HELP:
               _loc2_ = "UISwf_HuSongIcon_Help";
               break;
            case TYPE_XIANHUA:
               _loc2_ = "UISwf_HuoDongIcon_Flower";
         }
         if(_loc2_)
         {
            this._icon = new UISwfMovieClipAgent(_loc2_,true).mcIgnoreLoading;
         }
         this.gridAnimation = new EquipAnimationF();
         this.gridAnimation.mouseChildren = this.gridAnimation.mouseEnabled = false;
         this.gridAnimation.x = this.gridAnimation.y = 3;
         if(this._icon)
         {
            addChild(this._icon);
            this.normalizeFriendIcon();
         }
         addChild(this.gridAnimation);
         this._toolTip = MToolTipText.createToolTip(stage,this,CUE_GRID_TYPE_NAMES[this._type]);
      }
      
      private function createFriendFallbackIcon() : DisplayObject
      {
         var _loc1_:Sprite = new Sprite();
         _loc1_.graphics.beginFill(132097,0.96);
         _loc1_.graphics.lineStyle(2,16763904,1);
         _loc1_.graphics.drawRoundRect(2,2,36,36,6,6);
         _loc1_.graphics.endFill();
         _loc1_.graphics.lineStyle(2,16777215,1);
         _loc1_.graphics.drawCircle(20,13,5);
         _loc1_.graphics.moveTo(11,28);
         _loc1_.graphics.curveTo(20,18,29,28);
         _loc1_.graphics.lineStyle(2,16763904,1);
         _loc1_.graphics.moveTo(29,11);
         _loc1_.graphics.lineTo(29,21);
         _loc1_.graphics.moveTo(24,16);
         _loc1_.graphics.lineTo(34,16);
         _loc1_.mouseChildren = false;
         _loc1_.mouseEnabled = false;
         return _loc1_;
      }
      
      private function loadFriendIcon() : void
      {
         this._friendIconLoader = new Loader();
         this._friendIconLoader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onFriendIconComplete,false,0,true);
         this._friendIconLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onFriendIconError,false,0,true);
         this._friendIconLoader.load(new URLRequest(Config.BASE_URL + "images/friend_grid_invite.png"));
      }
      
      private function onFriendIconComplete(param1:Event) : void
      {
         var _loc2_:DisplayObject = null;
         param1.target.removeEventListener(Event.COMPLETE,this.onFriendIconComplete);
         param1.target.removeEventListener(IOErrorEvent.IO_ERROR,this.onFriendIconError);
         if(!this._friendIconLoader || !this._friendIconLoader.content)
         {
            return;
         }
         _loc2_ = this._friendIconLoader.content as DisplayObject;
         if(Boolean(this._icon) && this._icon.parent == this)
         {
            removeChild(this._icon);
         }
         this._icon = _loc2_;
         this.normalizeFriendIcon();
         if(this.gridAnimation && this.gridAnimation.parent == this)
         {
            addChildAt(this._icon,getChildIndex(this.gridAnimation));
         }
         else
         {
            addChild(this._icon);
         }
      }
      
      private function onFriendIconError(param1:IOErrorEvent) : void
      {
         param1.target.removeEventListener(Event.COMPLETE,this.onFriendIconComplete);
         param1.target.removeEventListener(IOErrorEvent.IO_ERROR,this.onFriendIconError);
      }
      
      private function normalizeFriendIcon() : void
      {
         var _loc1_:Number = Number(NaN);
         var _loc2_:Rectangle = null;
         if(!this._icon || this._type != TYPE_FRIEND)
         {
            return;
         }
         this._icon.scaleX = this._icon.scaleY = 1;
         _loc2_ = this._icon.getBounds(this._icon);
         if(_loc2_.width <= 0 || _loc2_.height <= 0)
         {
            return;
         }
         _loc1_ = Math.min(FRIEND_ICON_SIZE / _loc2_.width,FRIEND_ICON_SIZE / _loc2_.height,1);
         this._icon.scaleX = this._icon.scaleY = _loc1_;
         this._icon.x = FRIEND_ICON_OFFSET + (FRIEND_ICON_SIZE - _loc2_.width * _loc1_) / 2 - _loc2_.x * _loc1_;
         this._icon.y = FRIEND_ICON_OFFSET + (FRIEND_ICON_SIZE - _loc2_.height * _loc1_) / 2 - _loc2_.y * _loc1_;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      private function onClickHand(param1:MouseEvent) : void
      {
         var _loc2_:String = "";
         switch(this._type)
         {
            case TYPE_FRIEND:
               _loc2_ = CueEvent.FRIEND_ADD;
               break;
            case TYPE_TEAM_INVITE:
               _loc2_ = CueEvent.TROOP_INVITE;
               break;
            case TYPE_TEAM_APPLY:
               _loc2_ = CueEvent.TROOP_APPLY;
               break;
            case TYPE_TRADE:
               _loc2_ = CueEvent.TRADE_INVITE;
               break;
            case TYPE_HEAL:
               _loc2_ = CueEvent.HEAL_INVITE;
               break;
            case TYPE_FAMILY_INVITE:
               _loc2_ = CueEvent.FAMILY_INVITE;
               break;
            case TYPE_FAMILY_APPLY:
               _loc2_ = CueEvent.FAMILY_APPLY;
               break;
            case TYPE_ITEM_CRASH:
               _loc2_ = CueEvent.ITEM_CRASH;
               break;
            case TYPE_QIUHUN:
               _loc2_ = CueEvent.QIUHUN_SHENQING;
               break;
            case TYPE_BAISHI:
               _loc2_ = CueEvent.BAISHI_SHENQING;
               break;
            case TYPE_SHOUTU:
               _loc2_ = CueEvent.SHOUTU_SHENQING;
               break;
            case TYPE_ZHANBAO:
               _loc2_ = CueEvent.PVP_ZHANBAO;
               break;
            case TYPE_JOIN_ZHONGREN:
               _loc2_ = CueEvent.JOIN_ZHONGREN;
               break;
            case TYPE_GOLD_SOLD:
               _loc2_ = CueEvent.GOLD_SOLD;
               break;
            case TYPE_HUSONG_FAMILY_HELP:
               _loc2_ = CueEvent.HUSONG_FAMILY_HELP;
               break;
            case TYPE_XIANHUA:
               _loc2_ = CueEvent.XIANHUA_RECEIVE;
         }
         if(_loc2_ != "")
         {
            dispatchEvent(new CueEvent(_loc2_,this._data));
         }
         this.destroy();
         CueManage.getInstance().delMsg(this._id);
      }
   }
}

