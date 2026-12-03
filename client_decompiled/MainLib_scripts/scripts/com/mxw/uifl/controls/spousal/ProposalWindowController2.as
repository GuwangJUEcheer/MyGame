package com.mxw.uifl.controls.spousal
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.uiManage.CueManage;
   import com.mxw.uifl.utils.TraceUtil;
   
   public class ProposalWindowController2
   {
      
      private static var proposalController:ProposalWindowController2;
      
      private static var _isInputYupei:Boolean = false;
      
      private var _playrdata:Object;
      
      private var hunjieEffectArr:Array = [];
      
      private var _duijieItemData:Object;
      
      private var hunjieSkillArr:Array = [];
      
      public function ProposalWindowController2()
      {
         super();
      }
      
      public static function getInstance() : ProposalWindowController2
      {
         if(proposalController == null)
         {
            proposalController = new ProposalWindowController2();
         }
         return proposalController;
      }
      
      public function get duijieItem() : Object
      {
         return this._duijieItemData;
      }
      
      public function setHunjieAbility() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         this.hunjieSkillArr = [];
         if(this._duijieItemData.exceptionList)
         {
            _loc1_ = this._duijieItemData.exceptionList;
            _loc2_ = int(_loc1_.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = API.dataCenter.getSkillObject(_loc1_[_loc3_].skillId);
               _loc4_.floor = _loc1_[_loc3_].skillLevel;
               this.hunjieSkillArr.push(_loc4_);
               _loc3_++;
            }
         }
      }
      
      public function receiveTaRequest(param1:Object) : void
      {
         CueManage.getInstance().addMsg(CueGird.TYPE_QIUHUN,param1);
      }
      
      public function setData(param1:Object) : void
      {
         this._playrdata = param1;
         API.ui.content.showProposalWindow2(param1);
         this.setYupeiItemData();
      }
      
      public function set isInputYupei(param1:Boolean) : void
      {
         _isInputYupei = param1;
      }
      
      public function setYupeiItemData() : void
      {
         this.setHenjieItemData();
         this.setHunjieAbility();
         this.setHunjieEffect();
         if(API.ui.content.proposalWindow2)
         {
            API.ui.content.proposalWindow2.setYupeiItemData(this._duijieItemData);
            API.ui.content.proposalWindow2.setHunjieAbility(this.hunjieSkillArr);
            API.ui.content.proposalWindow2.setHunjieEffect(this.hunjieEffectArr);
         }
      }
      
      public function setHunjieEffect() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.hunjieEffectArr = [];
         if(this._duijieItemData.ringPairList)
         {
            _loc1_ = this._duijieItemData.ringPairList;
            _loc2_ = int(_loc1_.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               TraceUtil.debugTrace(_loc1_[_loc3_].itemId);
               TraceUtil.debugTrace(ItemFactory.createSingleItem(_loc1_[_loc3_].itemId));
               this.hunjieEffectArr.push(ItemFactory.createSingleItem(_loc1_[_loc3_].itemId));
               _loc3_++;
            }
         }
      }
      
      public function get data() : Object
      {
         return this._playrdata;
      }
      
      public function setHenjieItemData() : void
      {
         this._duijieItemData = ItemFactory.createSingleItem(this._playrdata.item);
      }
      
      public function hideInputCursor() : void
      {
         if(API.ui.content.proposalWindow)
         {
            API.ui.content.proposalWindow.hideInputCursor();
         }
      }
      
      public function get isInputYupei() : Boolean
      {
         return _isInputYupei;
      }
   }
}

