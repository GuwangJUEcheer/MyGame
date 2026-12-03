package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.mentoring.CommendTeacherOrPrentice;
   import com.mxw.uifl.controls.spousal.ProposalWindowController2;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import flash.display.Sprite;
   
   public class CuePane extends Sprite
   {
      
      private var friendData:Object;
      
      private var qiuhunData:Object;
      
      private var tradeData:Object;
      
      private var troopData:Object;
      
      public function CuePane()
      {
         super();
         graphics.beginFill(16711680,0);
         graphics.drawRect(0,0,800,50);
         graphics.endFill();
         mouseEnabled = false;
         addEventListener(CueEvent.FRIEND_ADD,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.TROOP_INVITE,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.TROOP_APPLY,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.TRADE_INVITE,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.HEAL_INVITE,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.FAMILY_INVITE,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.FAMILY_APPLY,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.QIUHUN_SHENQING,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.BAISHI_SHENQING,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.SHOUTU_SHENQING,this.__cueEventHandler,false,0,true);
         addEventListener(CueEvent.GOLD_SOLD,this.__cueEventHandler,false,0,true);
      }
      
      private function __cueEventHandler(param1:CueEvent) : void
      {
         switch(param1.type)
         {
            case CueEvent.FRIEND_ADD:
               this.friendData = param1.data;
               MDialog.showMessageDialog(CN.replaceString(CN.FRIEND_INVITE_YOU_TIP,param1.data.name),stage,this.__confirmAddFriend,true,MDialog.OK | MDialog.CANCEL);
               break;
            case CueEvent.TROOP_INVITE:
               this.troopData = param1.data;
               MDialog.showMessageDialog(CN.replaceString(CN.TROOP_INVITE_YOU_TIP,param1.data.captainName),stage,this.__confirmJoinTroop,true,MDialog.OK | MDialog.CANCEL);
               break;
            case CueEvent.TROOP_APPLY:
               this.troopData = param1.data;
               MDialog.showMessageDialog(CN.replaceString(CN.TROOP_APPLY_TIP,param1.data.partyCharName),stage,this.__confirmAcceptApplyTroop,true,MDialog.OK | MDialog.CANCEL);
               break;
            case CueEvent.TRADE_INVITE:
               this.tradeData = param1.data;
               MDialog.showMessageDialog(CN.replaceString(CN.TRADE_USER_INFO_BTN_TRADE_INVITE,param1.data.name as String),stage,this.__confirmAcceptTradeInvite,true,MDialog.OK | MDialog.CANCEL);
               break;
            case CueEvent.HEAL_INVITE:
               API.ui.content.reverseDisplay(UIConfig.YAO_QING_SHUANG_XIU_WINDOW_F);
               if(API.ui.content.yaoqingShuangxiuWindow)
               {
                  API.ui.content.yaoqingShuangxiuWindow.setData(param1.data);
               }
               break;
            case CueEvent.FAMILY_INVITE:
            case CueEvent.FAMILY_APPLY:
               break;
            case CueEvent.QIUHUN_SHENQING:
               this.qiuhunData = param1.data;
               ProposalWindowController2.getInstance().setData(this.qiuhunData);
               break;
            case CueEvent.BAISHI_SHENQING:
               API.ui.content.showCommendTeacherOrPrentice(param1.data,CommendTeacherOrPrentice.TYPE_TEACHER);
               break;
            case CueEvent.SHOUTU_SHENQING:
               API.ui.content.showCommendTeacherOrPrentice(param1.data,CommendTeacherOrPrentice.TYPE_PRENTICE);
               break;
            case CueEvent.GOLD_SOLD:
               MDialog.showMessageDialog(this.getGold_SoldStr(param1.data),stage);
         }
      }
      
      private function __confirmAcceptTradeInvite(param1:int) : void
      {
         var _loc2_:TradeWindowEvent = null;
         if(param1 == MDialog.OK)
         {
            _loc2_ = new TradeWindowEvent(TradeWindowEvent.ACCEPT_INVITE);
         }
         else
         {
            _loc2_ = new TradeWindowEvent(TradeWindowEvent.REFUSE_INVITE);
         }
         _loc2_.id = this.tradeData.id;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function __confirmAcceptApplyTroop(param1:int) : void
      {
         var _loc2_:TroopWindowEvent = null;
         if(param1 == MDialog.OK)
         {
            _loc2_ = new TroopWindowEvent(TroopWindowEvent.ACCEPT_APPLY);
         }
         else
         {
            _loc2_ = new TroopWindowEvent(TroopWindowEvent.REFUSE_APPLY);
         }
         _loc2_.charName = this.troopData.partyCharName;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function __confirmJoinTroop(param1:int) : void
      {
         var _loc2_:TroopWindowEvent = null;
         if(param1 == MDialog.OK)
         {
            _loc2_ = new TroopWindowEvent(TroopWindowEvent.ACCEPT_INVITE);
         }
         else
         {
            _loc2_ = new TroopWindowEvent(TroopWindowEvent.REFUSE_INVITE);
            _loc2_.charName = this.troopData.captainName;
         }
         _loc2_.troopId = this.troopData.troopId;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function getGold_SoldStr(param1:Object) : String
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc2_:Object = param1;
         if(_loc2_.isJingbi)
         {
            _loc4_ = _loc2_.value + LangUtil.get("COIN");
            _loc5_ = _loc2_.quantity + LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_2");
            _loc6_ = String(int(_loc2_.quantity * 0.05 * 0.5));
         }
         else
         {
            _loc4_ = _loc2_.value + LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_2");
            _loc5_ = _loc2_.quantity + LangUtil.get("COIN");
            _loc6_ = String(int(_loc2_.value * 0.05));
         }
         if(_loc2_.succ)
         {
            _loc3_ = CN.replaceString(LangUtil.get("GOLDSOLD_TIP_CASHSHOP"),_loc5_,_loc4_,_loc6_);
         }
         else
         {
            _loc3_ = CN.replaceString(LangUtil.get("GoldNOTSOLD_TIP_CASHSHOP"),_loc5_,_loc4_);
         }
         return _loc3_;
      }
      
      private function __confirmAddFriend(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            API.client.Friend_requestAcceptFriend(this.friendData.id);
         }
      }
   }
}

