package com.mxw.uifl.controls.acticon
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.juedou.JueDouManager;
   import com.mxw.uifl.events.CueEventIcon;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   
   public class CueGirdIcon extends Sprite
   {
      
      public static const CUE_GRID_TYPE_NAMES:Array = [LangUtil.get("HUODONGZHIGUAN_ICON_1_TIP"),LangUtil.get("HUODONGZHIGUAN_ICON_2_TIP"),LangUtil.get("HUODONGZHIGUAN_ICON_3_TIP"),LangUtil.get("HUODONGZHIGUAN_ICON_4_TIP"),LangUtil.get("OLDPLAYER_ICON_TIP"),LangUtil.get("MUYEBATTLE_ICON_TIP"),LangUtil.get("HUSONG_WINDOW_TITLE"),LangUtil.get("JUEDOU_TITLE"),LangUtil.get("CHUNJIEHUODONG_TITLE"),LangUtil.get("KUAFUCHARGE_TITLE")];
      
      public static var TYPE_CAOZHIJIAN_ZHAN:int = 0;
      
      public static var TYPE_LINGDANG_ZHAN:int = 1;
      
      public static var TYPE_SHILIAN_ZHAN:int = 2;
      
      public static var TYPE_FAMILYBOSS_ZHAN:int = 3;
      
      public static var TYPE_OLDPLAYER_HUIGUI:int = 4;
      
      public static var TYPE_MUYE_BATTLE:int = 5;
      
      public static var TYPE_HUSONG_ICON:int = 6;
      
      public static var TYPE_JUEDOU_ICON:int = 7;
      
      public static var TYPE_CHUNJIEHUODONG_ICON:int = 8;
      
      public static var TYPE_KUAFUCHARGE_ICON:int = 9;
      
      private static var FLAG_ID:int = 0;
      
      private var _toolTip:MToolTipText;
      
      private var _curSpeed:int = 2;
      
      private var _data:Object;
      
      private var _icon:DisplayObject;
      
      private var _type:int;
      
      private var _id:int;
      
      private var _curBlue:int = 6;
      
      public function CueGirdIcon(param1:int, param2:Object)
      {
         super();
         this.buttonMode = true;
         this._id = FLAG_ID;
         var _loc4_:int = int(FLAG_ID + 1);
         FLAG_ID = _loc4_;
         this._type = param1;
         this._data = param2;
         this.initIcon(param1);
         addEventListener(MouseEvent.CLICK,this.onClickHand,false,0,true);
         addEventListener(Event.ENTER_FRAME,this.onEnterFrame,false,0,true);
      }
      
      public function destroy() : void
      {
         removeEventListener(MouseEvent.CLICK,this.onClickHand);
         this.removeFlash();
         if(this._toolTip)
         {
            this._toolTip.removeTip();
            this._toolTip = null;
         }
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
         CueManageIcon.getInstance().delMsg(this._id);
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         if(!this._icon)
         {
            return;
         }
         this._icon.filters = [new GlowFilter(16773120,1,this._curBlue,this._curBlue)];
         this._curBlue += this._curSpeed * 2;
         if(this._curBlue >= 20)
         {
            this._curSpeed *= -1;
         }
         if(this._curBlue <= 6)
         {
            this._curSpeed *= -1;
         }
      }
      
      public function tweenOncomplete() : void
      {
         dispatchEvent(new CueEventIcon(CueEventIcon.TWEEN_ONCOMPLETE,null));
      }
      
      private function canClick() : Boolean
      {
         var _loc1_:Boolean = true;
         if(HuSongQuestManager.getInstance().enblePve() || ActivityShowStartIconManager.getInstance().huoDongZhong() || JueDouManager.getInstance().isJueDouZhong())
         {
            _loc1_ = false;
         }
         return _loc1_;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function initIcon(param1:int) : void
      {
         var _loc2_:String = null;
         switch(param1)
         {
            case TYPE_CAOZHIJIAN_ZHAN:
               _loc2_ = "UISwf_HuoDongIcon_CaoZhiJian";
               break;
            case TYPE_LINGDANG_ZHAN:
               _loc2_ = "UISwf_HuoDongIcon_LingDang";
               break;
            case TYPE_SHILIAN_ZHAN:
               _loc2_ = "UISwf_HuoDongIcon_KaKaXi";
               break;
            case TYPE_FAMILYBOSS_ZHAN:
               _loc2_ = "UISwf_HuoDongIcon_WeiShou";
               break;
            case TYPE_OLDPLAYER_HUIGUI:
               _loc2_ = "UISwf_HuoDongIcon_OldPlayer";
               break;
            case TYPE_MUYE_BATTLE:
               _loc2_ = "UISwf_HuoDongIcon_MuYeBattle";
               break;
            case TYPE_HUSONG_ICON:
               _loc2_ = "UISwf_HuoDongIcon_HuSong";
               break;
            case TYPE_JUEDOU_ICON:
               _loc2_ = "UISwf_HuoDongIcon_juedou";
               break;
            case TYPE_CHUNJIEHUODONG_ICON:
               _loc2_ = "UISwf_HuoDongIcon_chunjie";
               break;
            case TYPE_KUAFUCHARGE_ICON:
               _loc2_ = "UISwf_HuoDongIcon_kuafucharge";
         }
         if(_loc2_)
         {
            this._icon = new UISwfMovieClipAgent(_loc2_,true).mcIgnoreLoading;
         }
         addChild(this._icon);
         this._toolTip = MToolTipText.createToolTip(stage,this,CUE_GRID_TYPE_NAMES[this._type]);
      }
      
      public function removeFlash() : void
      {
         if(!this._icon)
         {
            return;
         }
         if(this._icon.filters)
         {
            this._icon.filters = null;
            removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         }
      }
      
      public function get type() : Object
      {
         return this._type;
      }
      
      private function onClickHand(param1:MouseEvent) : void
      {
         var _loc2_:String = "";
         switch(this._type)
         {
            case TYPE_CAOZHIJIAN_ZHAN:
               _loc2_ = CueEventIcon.ZHAN_CAOZHIJIAN;
               break;
            case TYPE_LINGDANG_ZHAN:
               _loc2_ = CueEventIcon.ZHAN_LINGDANG;
               break;
            case TYPE_SHILIAN_ZHAN:
               _loc2_ = CueEventIcon.ZHAN_RENSHUSHILIAN;
               break;
            case TYPE_FAMILYBOSS_ZHAN:
               _loc2_ = CueEventIcon.ZHAN_FAMILYBOSS;
               break;
            case TYPE_OLDPLAYER_HUIGUI:
               _loc2_ = CueEventIcon.ACTIVETY_OLDPLAYER;
               break;
            case TYPE_MUYE_BATTLE:
               _loc2_ = CueEventIcon.MUYE_BATTLE;
               break;
            case TYPE_HUSONG_ICON:
               _loc2_ = CueEventIcon.HUSONG_ICON;
               break;
            case TYPE_JUEDOU_ICON:
               _loc2_ = CueEventIcon.JUEDOU_ICON;
               break;
            case TYPE_CHUNJIEHUODONG_ICON:
               _loc2_ = CueEventIcon.CHUNJIEHUODONG_ICON;
               break;
            case TYPE_KUAFUCHARGE_ICON:
               _loc2_ = CueEventIcon.KUAFUCHARGE_ICON;
         }
         if(!this.canClick())
         {
            return;
         }
         if(_loc2_ != "")
         {
            dispatchEvent(new CueEventIcon(_loc2_,this._data));
         }
      }
   }
}

