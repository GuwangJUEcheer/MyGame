package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.data.SkillReqTable;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.SkillWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormatAlign;
   
   public class SkillUpgradeConditionPane extends Sprite
   {
      
      public var mReqBreathLabel:MLabel;
      
      public var reqLevelLabel:TextField;
      
      private var _data:Object;
      
      private var lastId:int = -1;
      
      public var reqLevelText:TextField;
      
      private var _shengJiTiaoJian:DisplayObject;
      
      private var lastUpgradeTime:Date;
      
      public var reqCoinText:TextField;
      
      public var upgradeBtn:MButton3;
      
      public var mReqLevelLabel:MLabel;
      
      public var reqCoinLabel:TextField;
      
      public var _isMyself:Boolean = true;
      
      public var reqBreathText:TextField;
      
      public var tipText:TextField;
      
      public var mReqCoinLabel:MLabel;
      
      public var reqBreathLabel:TextField;
      
      public var mTipText:MLabel;
      
      public function SkillUpgradeConditionPane()
      {
         super();
         this._shengJiTiaoJian = BaseUtil.getLabel2(LangUtilUI.get("UI_56"),56);
         this._shengJiTiaoJian.x = 77;
         this._shengJiTiaoJian.y = 2;
         addChild(this._shengJiTiaoJian);
         this.lastUpgradeTime = new Date();
         this.reqLevelText.filters = this.reqCoinText.filters = this.reqBreathText.filters = BaseUtil.getGlowFilter();
         this.reqLevelLabel.visible = false;
         this.reqCoinLabel.visible = false;
         this.reqBreathLabel.visible = false;
         this.tipText.visible = false;
         this.mReqLevelLabel = this.createLabel(CN.SKILL_STUDY_REQ_LEVEL,16748800,9,24,54);
         this.mReqCoinLabel = this.createLabel(CN.SKILL_UPGRADE_REQ_COIN,16748800,9,42,54);
         this.mReqBreathLabel = this.createLabel(CN.SKILL_UPGRADE_REQ_BREATH,16748800,9,60,54);
         this.mTipText = this.createLabel(CN.SKILL_DRAG_TIP,65280,0,120,200);
         this.mTipText.align = TextFormatAlign.CENTER;
         this.removeData();
         this.upgradeBtn.tf.text = CN.SKILL_UPGRADE_BTN_TEXT;
         this.upgradeBtn.enabled = false;
         this.upgradeBtn.width = 40;
         this.upgradeBtn.addEventListener(MouseEvent.CLICK,this.__upgrade,false,0,true);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:int = 0;
         this.removeData();
         if(param1)
         {
            if(Boolean(this._data) && param1.id != this._data.id)
            {
               this.lastId = this._data.id;
            }
            this._data = param1;
            _loc2_ = param1.upgradeReqTotalBreath - param1.upgradeCurrentBreath;
            this.reqLevelText.text = param1.upgradeReqLevel;
            this.reqLevelText.textColor = API.dataCenter.stats.level >= SkillReqTable.getSkillReqLevel(param1.floor + 1) ? 32262 : 14681092;
            this.reqCoinText.text = param1.upgradeReqCoin;
            this.reqCoinText.textColor = API.dataCenter.cocoNuts >= param1.upgradeReqCoin ? 32262 : 14681092;
            this.reqBreathText.text = _loc2_ + "";
            this.reqBreathText.textColor = API.dataCenter.stats.zq >= _loc2_ ? 32262 : 14681092;
            if(this._isMyself)
            {
               this.upgradeBtn.enabled = API.dataCenter.stats.level >= param1.upgradeReqLevel && API.dataCenter.cocoNuts >= param1.upgradeReqCoin && API.dataCenter.stats.zq >= _loc2_ && param1.floor < API.dataCenter.stats.level;
            }
            else
            {
               this.upgradeBtn.enabled = false;
            }
         }
      }
      
      public function isMyself(param1:Boolean) : void
      {
         this._isMyself = param1;
      }
      
      private function removeData() : void
      {
         this.reqLevelText.text = this.reqCoinText.text = this.reqBreathText.text = "";
         this.upgradeBtn.enabled = false;
      }
      
      public function refresh() : void
      {
         if(visible)
         {
            this.setData(this._data);
         }
      }
      
      private function createLabel(param1:String, param2:uint, param3:int, param4:int, param5:int) : MLabel
      {
         var _loc6_:MLabel = BaseUtil.getLabel(param1,param2);
         _loc6_.adjustContent = false;
         _loc6_.x = param3;
         _loc6_.y = param4;
         _loc6_.width = param5 + 6;
         addChild(_loc6_);
         return _loc6_;
      }
      
      private function checkTime() : Boolean
      {
         if(this.lastId != this._data.id)
         {
            this.lastId = this._data.id;
            return true;
         }
         var _loc1_:Date = new Date();
         var _loc2_:Number = _loc1_.getTime() - this.lastUpgradeTime.getTime();
         if(_loc2_ > 500)
         {
            this.lastUpgradeTime = _loc1_;
            return true;
         }
         return false;
      }
      
      private function __upgrade(param1:MouseEvent) : void
      {
         var _loc2_:SkillWindowEvent = null;
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this.checkTime())
         {
            this.upgradeBtn.enabled = false;
            API.ui.content.removeSkillUpdateRightTips(MessageTipPane2.TYPE_SKILL_LEVEL_UP,this._data.id);
            _loc2_ = new SkillWindowEvent(SkillWindowEvent.UPGRADE);
            _loc2_.skillId = this._data.id;
            EventManager.dispatchEvent(_loc2_);
         }
      }
   }
}

