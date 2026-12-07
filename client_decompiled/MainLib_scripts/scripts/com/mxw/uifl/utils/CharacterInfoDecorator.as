package com.mxw.uifl.utils
{
   import com.mxw.common.tools.JobTool;
   import com.mxw.data.CharacterStats;
   import com.mxw.data.ExpTable;
   
   public class CharacterInfoDecorator
   {
      
      private var characterStat:CharacterStats;
      
      public function CharacterInfoDecorator(param1:CharacterStats)
      {
         super();
         this.characterStat = param1;
      }
      
      public function get charName() : String
      {
         return this.characterStat.name;
      }
      
      public function get mp() : int
      {
         return this.characterStat.mp;
      }
      
      public function get maxMp() : int
      {
         return this.characterStat.maxMp;
      }
      
      public function get hp() : int
      {
         return this.characterStat.hp;
      }
      
      public function get level() : int
      {
         return this.characterStat.level;
      }
      
      public function get maxHp() : int
      {
         return this.characterStat.maxHp;
      }
      
      public function get accountName() : String
      {
         return this.characterStat.name;
      }
      
      public function get maxExp() : Number
      {
         return ExpTable.getExpNeededForLevel(this.characterStat.level);
      }
      
      public function get id() : int
      {
         return this.characterStat.id;
      }
      
      public function get profession() : String
      {
         return JobTool.getJobString(this.characterStat.job);
      }
      
      public function get exp() : Number
      {
         return this.characterStat.experience;
      }
   }
}

